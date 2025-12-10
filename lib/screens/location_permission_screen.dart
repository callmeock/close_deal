import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';
import 'notification_permission_screen.dart';

class LocationPermissionScreen extends StatefulWidget {
  const LocationPermissionScreen({super.key});

  @override
  State<LocationPermissionScreen> createState() => _LocationPermissionScreenState();
}

class _LocationPermissionScreenState extends State<LocationPermissionScreen> {
  bool _isRequesting = false;
  String? _errorMessage;
  bool _hasForegroundPermission = false;
  bool _hasBackgroundPermission = false;

  @override
  void initState() {
    super.initState();
    // Don't check permissions on init - only when user taps "İzin Ver"
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isRequesting = true;
      _errorMessage = null;
    });

    try {
      
      // Check if location services are enabled (Story 10.4)
      // Handles location unavailable scenarios gracefully (FR75) - Story 10.4
      // If location services disabled: Instructions to enable (Story 10.4)
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _errorMessage = 'Konum servisleri kapalı. Lütfen ayarlardan açın.';
          _isRequesting = false;
        });
        return;
      }

      // Request foreground location permission (FR16)
      LocationPermission permission = await Geolocator.checkPermission();
      
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        
        // If permission denied: Link to device settings (Story 10.4)
        // Handles location permission denial gracefully (Story 10.4)
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Konum izni reddedildi. Yakındaki kampanyaları görmek için izin gereklidir.';
            _isRequesting = false;
          });
          return;
        }
        
        // If permission denied forever: Link to device settings (Story 10.4)
        // Handles location permission denial gracefully (Story 10.4)
        if (permission == LocationPermission.deniedForever) {
          setState(() {
            _errorMessage = 'Konum izni kalıcı olarak reddedildi. Ayarlardan açabilirsiniz.';
            _hasForegroundPermission = false;
            _isRequesting = false;
          });
          return;
        }
      }

      // Foreground permission granted
      setState(() {
        _hasForegroundPermission = true;
      });

      // Get current location after permission is granted
      // This ensures location is available for campaign filtering
      // Use a timeout to avoid blocking the UI
      try {
        final locationService = LocationService();
        // Wait a bit for iOS to process the permission grant
        await Future.delayed(const Duration(milliseconds: 500));
        final position = await locationService.getCurrentLocation();
        if (position != null) {
          debugPrint('Konum izni verildikten sonra konum alındı: ${position.latitude}, ${position.longitude}');
        } else {
          debugPrint('Konum izni verildi ama konum alınamadı (timeout veya GPS kapalı olabilir)');
        }
      } catch (e) {
        debugPrint('Konum alınamadı (izin verildikten sonra): $e');
        // Continue anyway - location will be requested later when needed
      }

      // Request background location permission with clear explanation (FR17)
      if (permission != LocationPermission.always) {
        // On Android, we need to request background permission separately
        // On iOS, we request "Always" permission which includes background
        permission = await Geolocator.requestPermission();
        
        if (permission == LocationPermission.always) {
          setState(() {
            _hasBackgroundPermission = true;
          });
        } else {
          // Background permission not granted, but foreground is OK
          setState(() {
            _hasBackgroundPermission = false;
          });
        }
      } else {
        setState(() {
          _hasBackgroundPermission = true;
        });
      }

      // Navigate to notification permission screen (Story 2.4)
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const NotificationPermissionScreen(),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Bir hata oluştu: $e';
        _isRequesting = false;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isRequesting = false;
        });
      }
    }
  }

  /// Open device settings (Story 4.7)
  /// 
  /// Provides clear guidance to enable in device settings (FR25)
  /// Shows "Ayarlara Git" (Go to Settings) button that opens device settings
  Future<void> _openSettings() async {
    // Opens device settings for app (Story 4.7)
    // User can enable location permission from settings
    await Geolocator.openAppSettings();
  }

  /// Skip location permission (Story 4.7)
  /// 
  /// User can continue without location (degraded experience)
  /// App handles gracefully without crashing
  /// Continues to function with degraded experience (no location features)
  void _skip() {
    // User can continue without location (degraded experience) - Story 4.7
    // App handles gracefully without crashing
    // Navigate to notification permission screen (Story 2.4)
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const NotificationPermissionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konum İzni'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
                    children: [
                      const SizedBox(height: 32),
                      // Location icon
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.location_on,
                          size: 60,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 32),
                      // Main explanation
                      Text(
                        'Yakınındaki kampanyaları görmek için konum izni gerekli',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      // Background location explanation
                      Card(
                        color: Theme.of(context).colorScheme.surface,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: Theme.of(context).colorScheme.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Arka plan konum kullanımı',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Uygulama, seçtiğiniz markaların mağazalarının yanından geçtiğinizde size bildirim göndermek için arka planda konum bilginizi kullanır. Bu sayede hiçbir fırsatı kaçırmazsınız.',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      height: 1.5,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Permission rationale
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_active,
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Sevdiğiniz markaların mağazalarının yakınından geçtiğinizde size bildirim göndermek için konum bilginize ihtiyacımız var.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Error message if permission denied (Story 4.7)
                      // Displays informative message explaining benefits (FR24)
                      // Provides clear guidance to enable in device settings (FR25)
                      // Message is user-friendly and non-intrusive
                      if (_errorMessage != null) ...[
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.error.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.warning_amber_rounded,
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _errorMessage!,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: Theme.of(context).colorScheme.error,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              // Shows "Ayarlara Git" button when permission denied forever (Story 4.7)
                              // Provides clear guidance to enable in device settings (FR25)
                              if (_errorMessage!.contains('Ayarlardan') || 
                                  _errorMessage!.contains('Ayarlardan açabilirsiniz')) ...[
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: _openSettings,
                                  icon: const Icon(Icons.settings),
                                  label: const Text('Ayarlara Git'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
              // Permission status indicators - only show after permission is granted via button
              // Removed from initial view to prevent showing permission status before user action
              const SizedBox(height: 32),
              // Action buttons - now inside scroll area
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isRequesting ? null : _requestPermissions,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isRequesting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'İzin Ver',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isRequesting ? null : _skip,
                    child: const Text('Daha Sonra'),
                  ),
              const SizedBox(height: 24), // Bottom padding for scroll
            ],
          ),
        ),
      ),
    );
  }
}

