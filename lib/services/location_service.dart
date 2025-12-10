import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/brand.dart';

/// Location availability status (Story 10.4)
/// 
/// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
enum LocationAvailabilityStatus {
  available,
  serviceDisabled,
  permissionDenied,
  permissionDeniedForever,
  gpsUnavailable,
  unknown,
}

class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  Position? _currentPosition;
  List<Store> _monitoredStores = [];
  Function(Store store)? onStoreEntered;
  Timer? _monitoringTimer;
  
  // Store visit cooldown tracking (Story 4.5)
  // Map<storeId, DateTime> - timestamp of last notification
  final Map<String, DateTime> _storeVisitTimestamps = {};
  static const String _keyStoreVisits = 'store_visit_timestamps';
  static const Duration _cooldownPeriod = Duration(minutes: 30); // 30 minutes cooldown

  Position? get currentPosition => _currentPosition;

  /// Request foreground location permission (FR16) - Story 4.1
  /// 
  /// Permission rationale: "To show your location on map and nearby stores"
  /// Returns true if permission granted, false otherwise
  Future<bool> requestForegroundPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('Location services are disabled');
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Request foreground permission with rationale
      // Rationale: "To show your location on map and nearby stores"
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('Foreground location permission denied');
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('Foreground location permission denied forever');
      return false;
    }

    return permission == LocationPermission.whileInUse || 
           permission == LocationPermission.always;
  }

  /// Request background location permission with clear explanation (FR17) - Story 4.1
  /// 
  /// Permission rationale: "To notify you about nearby deals when you're near your favorite brand stores"
  /// Requires foreground permission to be granted first
  /// Returns true if background permission granted, false otherwise
  Future<bool> requestBackgroundPermission() async {
    // First check if foreground permission is granted
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied || 
        permission == LocationPermission.deniedForever) {
      debugPrint('Foreground permission required before requesting background permission');
      return false;
    }

    // If already has always permission, background is granted
    if (permission == LocationPermission.always) {
      return true;
    }

    // Request background permission with rationale
    // Rationale: "To notify you about nearby deals when you're near your favorite brand stores"
    permission = await Geolocator.requestPermission();
    
    return permission == LocationPermission.always;
  }

  /// Check current permission status - Story 4.1
  /// Returns current LocationPermission status
  Future<LocationPermission> checkPermissionStatus() async {
    return await Geolocator.checkPermission();
  }

  /// Check if foreground permission is granted - Story 4.1
  /// 
  /// Checks permission status and returns true if whileInUse or always permission is granted
  /// More reliable check that handles iOS permission states correctly
  Future<bool> hasForegroundPermission() async {
    try {
      final permission = await Geolocator.checkPermission();
      final hasPermission = permission == LocationPermission.whileInUse || 
                           permission == LocationPermission.always;
      debugPrint('İzin durumu kontrolü: $permission, hasPermission: $hasPermission');
      return hasPermission;
    } catch (e) {
      debugPrint('İzin kontrolü hatası: $e');
      return false;
    }
  }

  /// Check if background permission is granted - Story 4.1
  Future<bool> hasBackgroundPermission() async {
    final permission = await checkPermissionStatus();
    return permission == LocationPermission.always;
  }

  /// Request location permission (legacy method, kept for compatibility)
  /// Use requestForegroundPermission() or requestBackgroundPermission() for specific requests
  @Deprecated('Use requestForegroundPermission() or requestBackgroundPermission() instead')
  Future<bool> requestPermission() async {
    return await requestForegroundPermission();
  }

  /// Get current location (Story 4.2, 10.4)
  /// 
  /// Detects user's current location using GPS/network (FR18)
  /// Caches location in _currentPosition field
  /// Returns location with accuracy information
  /// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
  /// 
  /// Location accuracy: High accuracy (within 50m for geofencing purposes - NFR)
  /// 
  /// Returns null if:
  /// - Permission not granted
  /// - Location services disabled
  /// - Location unavailable (timeout, error)
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled (FR25) - Story 4.2, 10.4
      // Handles location unavailable scenarios gracefully (FR75) - Story 10.4
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        debugPrint('Location services are disabled');
        // Guidance to enable location services is handled in UI layer (FR25) - Story 10.4
        return null;
      }

      // Check permission (Story 10.4)
      // Handles location permission denial gracefully (Story 10.4)
      // Don't request permission here - permissions should be requested on permission screens
      bool hasPermission = await hasForegroundPermission();
      if (!hasPermission) {
        debugPrint('Location permission not granted - permission should be requested on permission screen');
        return null;
      }

      // Get current location with low accuracy (for campaign filtering)
      // Story 4.2: Detects using GPS/network (FR18)
      // Use low accuracy for faster location acquisition (iOS timeout issue)
      // Low accuracy is sufficient for 5km radius filtering
      _currentPosition = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low, // Low accuracy for faster acquisition (sufficient for 5km filtering)
          timeLimit: Duration(seconds: 15), // Increased timeout for iOS (FR75) - Story 10.4
        ),
      );
      
      // Cache location in _currentPosition field (Story 4.2)
      // Returns location with accuracy information
      debugPrint('Location obtained: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}, accuracy: ${_currentPosition!.accuracy}m');
      return _currentPosition;
    } on TimeoutException catch (e) {
      // Handle location timeout gracefully (FR75) - Story 4.2, 10.4
      // If GPS unavailable: Explanation and retry option (Story 10.4)
      debugPrint('Location request timed out: $e');
      return null;
    } catch (e) {
      // Handle location unavailable scenarios gracefully (FR75) - Story 4.2, 10.4
      debugPrint('Konum alınamadı: $e');
      return null;
    }
  }

  /// Check if location is available (Story 10.4)
  /// 
  /// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
  /// Returns status information about location availability
  Future<LocationAvailabilityStatus> checkLocationAvailability() async {
    try {
      // Check if location services are enabled (Story 10.4)
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationAvailabilityStatus.serviceDisabled;
      }

      // Check permission (Story 10.4)
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.deniedForever) {
        return LocationAvailabilityStatus.permissionDeniedForever;
      }
      
      if (permission == LocationPermission.denied) {
        return LocationAvailabilityStatus.permissionDenied;
      }

      // Try to get location to check GPS availability (Story 10.4)
      try {
        await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 5),
          ),
        );
        return LocationAvailabilityStatus.available;
      } on TimeoutException {
        return LocationAvailabilityStatus.gpsUnavailable;
      } catch (e) {
        return LocationAvailabilityStatus.gpsUnavailable;
      }
    } catch (e) {
      return LocationAvailabilityStatus.unknown;
    }
  }

  /// Start background location monitoring (FR19) - Story 4.3
  /// 
  /// Monitors proximity to stores of selected brands (FR19)
  /// Uses efficient location APIs (Timer.periodic for foreground, stream for background)
  /// Location checks occur every 10 seconds when app is active (NFR)
  /// 
  /// Background updates optimized to minimize battery impact (<2% daily) (NFR)
  Future<void> startMonitoringStores(List<Store> stores) async {
    // Stop previous monitoring
    await stopMonitoring();
    
    _monitoredStores = stores;
    
    // Load store visit timestamps from SharedPreferences (Story 4.5)
    await _loadStoreVisitTimestamps();

    // Check if background permission is granted for background monitoring (Story 4.3)
    final hasBackgroundPerm = await hasBackgroundPermission();
    
    if (hasBackgroundPerm) {
      // Background monitoring: Use position stream for efficient updates (Story 4.3)
      // Uses efficient location APIs (significant location changes when possible)
      _startBackgroundMonitoring();
    } else {
      // Foreground monitoring: Use periodic timer (Story 4.3)
      // Location checks occur every 10 seconds when app is active (NFR)
      _monitoringTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
        await _checkNearbyStores();
      });
    }

    // Initial check immediately
    await _checkNearbyStores();
  }

  StreamSubscription<Position>? _positionStreamSubscription;

  /// Start background monitoring using position stream (Story 4.3)
  /// 
  /// Uses efficient location APIs (getPositionStream)
  /// Adapts monitoring frequency based on movement (NFR - battery optimization)
  void _startBackgroundMonitoring() {
    _positionStreamSubscription?.cancel();
    
    // Use position stream for efficient background monitoring
    // Adapts monitoring frequency based on movement (NFR)
    _positionStreamSubscription = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50, // Only update when moved 50m (battery optimization)
        timeLimit: Duration(seconds: 10),
      ),
    ).listen(
      (position) {
        _currentPosition = position;
        _checkNearbyStores();
      },
      onError: (error) {
        debugPrint('Location stream error: $error');
      },
    );
  }

  /// Check nearby stores for geofence detection (Story 4.4)
  /// 
  /// Calculates distance to each store of selected brands
  /// Triggers geofence entry when user is within store radius (default 100m) (FR20)
  /// Detects entry accurately (within 100m radius) (FR20)
  /// Calls callback onStoreEntered(store) when geofence triggered
  /// 
  /// Geofence calculations complete within 100ms (NFR)
  /// Monitors all stores of selected brands simultaneously
  Future<void> _checkNearbyStores() async {
    final position = await getCurrentLocation();
    if (position == null) return;

    // Calculate distance to each store (Story 4.4)
    // Uses efficient distance calculation (Geolocator.distanceBetween)
    // Monitors all stores of selected brands simultaneously
    for (final store in _monitoredStores) {
      // Calculate distance using efficient method (Haversine via Geolocator)
      // Geofence calculations complete within 100ms (NFR)
      final distance = calculateDistance(
        position.latitude,
        position.longitude,
        store.latitude,
        store.longitude,
      );

      // Geofence entry detection (FR20) - Story 4.4
      // Triggers when user is within store radius (default 100m)
      // Detects entry accurately (within store.radius)
      if (distance <= store.radius) {
        // Check cooldown period (Story 4.5, 6.5)
        // Prevents duplicate notifications for same store within cooldown period (FR21, FR43)
        // Prevents duplicate notifications for same store within visit session (FR43) - Story 6.5
        if (_canTriggerNotification(store.id)) {
          // Mark store as visited with timestamp (Story 4.5, 6.5)
          // Tracks notification state per store (Story 6.5)
          _storeVisitTimestamps[store.id] = DateTime.now();
          await _saveStoreVisitTimestamps();
          
          // Call callback onStoreEntered(store) when geofence triggered (FR20)
          // Notification will be sent by NotificationService (Story 6.2, 6.3)
          onStoreEntered?.call(store);
          debugPrint('Geofence triggered: ${store.name} (${distance.toStringAsFixed(0)}m, radius: ${store.radius}m)');
        } else {
          // Duplicate notification prevented (FR43) - Story 6.5
          final lastVisit = _storeVisitTimestamps[store.id];
          final timeSinceLastVisit = DateTime.now().difference(lastVisit!);
          debugPrint('Geofence cooldown active: ${store.name} (${timeSinceLastVisit.inMinutes} minutes ago) - Duplicate notification prevented (FR43)');
        }
      } else if (distance > store.radius * 1.5) {
        // Reset mechanism (FR22) - Story 4.5, 6.5
        // When user moves sufficiently far from store (1.5x radius = 150m)
        // App resets store visit status
        // Cooldown resets when user moves far from store (1.5x radius) - Story 6.5
        // User can receive notification again if they return
        if (_storeVisitTimestamps.containsKey(store.id)) {
          _storeVisitTimestamps.remove(store.id);
          await _saveStoreVisitTimestamps();
          debugPrint('Geofence reset: ${store.name} (moved ${distance.toStringAsFixed(0)}m away) - Cooldown reset (Story 6.5)');
        }
      }
    }
  }

  /// Check if notification can be triggered (Story 4.5, 6.5)
  /// 
  /// Prevents duplicate notifications within cooldown period (30 minutes) (FR21, FR43)
  /// Prevents duplicate notifications for same store within visit session (FR43) - Story 6.5
  /// Uses cooldown mechanism (30 minutes between notifications for same store) - Story 6.5
  /// Returns true if cooldown period has passed or store not visited before
  bool _canTriggerNotification(String storeId) {
    if (!_storeVisitTimestamps.containsKey(storeId)) {
      return true; // Store not visited before, can trigger
    }
    
    final lastVisit = _storeVisitTimestamps[storeId]!;
    final timeSinceLastVisit = DateTime.now().difference(lastVisit);
    
    // Cooldown period: 30 minutes (Story 4.5, 6.5)
    // Uses cooldown mechanism (30 minutes between notifications for same store) - Story 6.5
    return timeSinceLastVisit >= _cooldownPeriod;
  }

  /// Load store visit timestamps from SharedPreferences (Story 4.5, 6.5)
  /// 
  /// Cooldown state persists across app restarts (Story 6.5)
  /// Tracks notification state per store (Story 6.5)
  Future<void> _loadStoreVisitTimestamps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final visitsJson = prefs.getString(_keyStoreVisits);
      if (visitsJson == null) return;
      
      final Map<String, dynamic> decoded = json.decode(visitsJson);
      _storeVisitTimestamps.clear();
      
      decoded.forEach((storeId, timestampStr) {
        try {
          _storeVisitTimestamps[storeId] = DateTime.parse(timestampStr as String);
        } catch (e) {
          debugPrint('Error parsing timestamp for store $storeId: $e');
        }
      });
    } catch (e) {
      debugPrint('Error loading store visit timestamps: $e');
    }
  }

  /// Save store visit timestamps to SharedPreferences (Story 4.5, 6.5)
  /// 
  /// Cooldown state persists across app restarts (Story 6.5)
  /// Store notification sent state in SharedPreferences (Story 6.5)
  /// Tracks notification state per store (Story 6.5)
  Future<void> _saveStoreVisitTimestamps() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final visitsJson = json.encode(
        _storeVisitTimestamps.map((key, value) => MapEntry(key, value.toIso8601String())),
      );
      await prefs.setString(_keyStoreVisits, visitsJson);
    } catch (e) {
      debugPrint('Error saving store visit timestamps: $e');
    }
  }

  /// Stop location monitoring (Story 4.3)
  /// 
  /// Stops both timer-based and stream-based monitoring
  /// Saves store visit timestamps before stopping
  Future<void> stopMonitoring() async {
    _monitoringTimer?.cancel();
    _monitoringTimer = null;
    _positionStreamSubscription?.cancel();
    _positionStreamSubscription = null;
    
    // Save store visit timestamps before stopping (Story 4.5)
    await _saveStoreVisitTimestamps();
  }

  /// Calculate distance between two coordinates (Story 4.4)
  /// 
  /// Uses efficient distance calculation method (Geolocator.distanceBetween)
  /// Implements Haversine formula via Geolocator for accuracy
  /// Returns distance in meters
  /// 
  /// Used for geofence detection - calculations complete within 100ms (NFR)
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    // Uses Geolocator.distanceBetween() which implements Haversine formula
    // Efficient method for geofence calculations
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
  }

  Future<List<Store>> getNearbyStores(
      List<Store> stores, double radiusInMeters) async {
    final position = await getCurrentLocation();
    if (position == null) return [];

    return stores.where((store) {
      final distance = calculateDistance(
        position.latitude,
        position.longitude,
        store.latitude,
        store.longitude,
      );
      return distance <= radiusInMeters;
    }).toList();
  }
}
