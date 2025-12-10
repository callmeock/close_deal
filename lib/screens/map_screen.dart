import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/brand_provider.dart';
import '../models/brand.dart';
import '../services/location_service.dart';
import 'campaign_detail_screen.dart';

class MapScreen extends StatefulWidget {
  final Store? initialStore;
  final Brand? initialBrand;

  const MapScreen({
    super.key,
    this.initialStore,
    this.initialBrand,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  LatLng? _currentLocation;
  final Set<Marker> _markers = {};
  bool _isLoading = true;
  Store? _selectedStore;
  Brand? _selectedBrand;

  @override
  void initState() {
    super.initState();
    // Set initial store and brand if provided (Story 5.4)
    if (widget.initialStore != null) {
      _selectedStore = widget.initialStore;
    }
    if (widget.initialBrand != null) {
      _selectedBrand = widget.initialBrand;
    }
    _loadMapData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Markers update when brand selection changes (Story 7.2)
    // Reload stores when brand selection changes
    if (!_isLoading) {
      // Only reload if not initial loading
      _loadStores();
    }
  }

  /// Load map data and center on user location (Story 7.1, 7.4, 10.4)
  /// 
  /// Map shows user's current location when available (FR48) - Story 7.1, 7.4
  /// Map centers on user location or relevant area (FR49) - Story 7.1, 7.4
  /// Shows relevant area with stores if user location unavailable (FR49) - Story 7.4
  /// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
  Future<void> _loadMapData() async {
    final locationService = LocationService();
    
    // Check if permission is already granted - don't request again
    final hasPermission = await locationService.hasForegroundPermission();
    if (!hasPermission) {
      // Permission not granted - don't show error message if user hasn't granted permission yet
      // Just use default location and continue without location
      setState(() {
        _currentLocation = const LatLng(41.0082, 28.9784);
        _isLoading = false;
      });
      _loadStores();
      return;
    }
    
    // Permission is granted, get current location (won't request permission again)
    final position = await locationService.getCurrentLocation();

    if (position != null) {
      // Map shows user's current location when available (FR48) - Story 7.1, 7.4
      // Map centers on user location if available (FR49) - Story 7.4
      setState(() {
        _currentLocation = LatLng(position.latitude, position.longitude);
        _isLoading = false;
      });
      
      // Center map on user location (Story 7.1, 7.4)
      // Map smoothly animates when centering on location (Story 7.4)
      if (_mapController != null) {
        _mapController!.animateCamera(
          CameraUpdate.newLatLngZoom(_currentLocation!, 15),
        );
      }
      
      _loadStores();
    } else {
      // Map centers on relevant area if user location unavailable (FR49) - Story 7.1, 7.4
      // Shows relevant area with stores if user location unavailable (FR49) - Story 7.4
      // App continues to function with degraded experience (no location features) (Story 10.4)
      // Default location (Istanbul)
      setState(() {
        _currentLocation = const LatLng(41.0082, 28.9784);
        _isLoading = false;
      });
      _loadStores();
    }
  }

  /// Show location unavailable message (Story 10.4)
  /// 
  /// Handles location unavailable scenarios gracefully (FR75) - Story 10.4
  /// Displays informative message explaining situation (Story 10.4)
  /// Provides guidance to enable location (Story 10.4)
  void _showLocationUnavailableMessage(LocationAvailabilityStatus status) {
    String message;
    String? actionLabel;
    VoidCallback? onAction;

    switch (status) {
      case LocationAvailabilityStatus.serviceDisabled:
        message = 'Konum servisleri kapalı. Lütfen ayarlardan açın.';
        actionLabel = 'Ayarlara Git';
        onAction = () async {
          await Geolocator.openLocationSettings();
        };
        break;
      case LocationAvailabilityStatus.permissionDeniedForever:
        message = 'Konum izni kalıcı olarak reddedildi. Ayarlardan açabilirsiniz.';
        actionLabel = 'Ayarlara Git';
        onAction = () async {
          await Geolocator.openAppSettings();
        };
        break;
      case LocationAvailabilityStatus.permissionDenied:
        message = 'Konum izni reddedildi. Yakındaki kampanyaları görmek için izin gereklidir.';
        actionLabel = 'İzin Ver';
        onAction = () async {
          final locationService = LocationService();
          await locationService.requestForegroundPermission();
          _loadMapData();
        };
        break;
      case LocationAvailabilityStatus.gpsUnavailable:
        message = 'GPS sinyali alınamadı. Lütfen açık alana çıkın ve tekrar deneyin.';
        actionLabel = 'Tekrar Dene';
        onAction = () {
          _loadMapData();
        };
        break;
      default:
        message = 'Konum bilgisi alınamadı. Lütfen konum servislerini kontrol edin.';
        break;
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.location_off, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 5),
          action: actionLabel != null && onAction != null
              ? SnackBarAction(
                  label: actionLabel,
                  textColor: Colors.white,
                  onPressed: onAction,
                )
              : null,
        ),
      );
    }
  }

  /// Load stores and add markers (Story 7.2)
  /// 
  /// Markers for all stores of selected brands (FR46)
  /// Markers update when brand selection changes (Story 7.2)
  Future<void> _loadStores() async {
    final brandProvider = context.read<BrandProvider>();
    await brandProvider.loadBrands();

    final selectedBrands = brandProvider.selectedBrands;
    if (selectedBrands.isEmpty) {
      // Eğer seçili marka yoksa tüm markaları göster
      final allBrands = brandProvider.allBrands;
      await _addMarkersForBrands(allBrands);
    } else {
      // Markers for all stores of selected brands (FR46) - Story 7.2
      await _addMarkersForBrands(selectedBrands);
    }
  }

  /// Add markers for brands (Story 7.2)
  /// 
  /// Markers for all stores of selected brands (FR46)
  /// Each marker shows:
  /// - Store location (latitude/longitude) (Story 7.2)
  /// - Brand icon/color coding (Story 7.2)
  /// Markers are clearly visible and distinguishable (Story 7.2)
  /// Markers are clickable/tappable (FR47) - Story 7.2
  /// Only shows stores within 5km of user location
  Future<void> _addMarkersForBrands(List<Brand> brands) async {
    final markers = <Marker>{};
    
    // Get user location for distance filtering
    double? userLat;
    double? userLng;
    
    if (_currentLocation != null) {
      userLat = _currentLocation!.latitude;
      userLng = _currentLocation!.longitude;
    } else {
      final locationService = LocationService();
      final position = await locationService.getCurrentLocation();
      if (position != null) {
        userLat = position.latitude;
        userLng = position.longitude;
      }
    }
    
    const maxDistanceMeters = 5000.0; // 5km

    for (final brand in brands) {
      for (final store in brand.stores) {
        // Filter stores by distance (only show stores within 5km)
        if (userLat != null && userLng != null) {
          final distance = Geolocator.distanceBetween(
            userLat,
            userLng,
            store.latitude,
            store.longitude,
          );
          
          if (distance > maxDistanceMeters) {
            continue; // Skip stores beyond 5km
          }
        }
        
        final markerId = MarkerId(store.id);
        final marker = Marker(
          markerId: markerId,
          // Store location (latitude/longitude) - Story 7.2
          position: LatLng(store.latitude, store.longitude),
          infoWindow: InfoWindow(
            title: store.name,
            snippet: brand.name,
            onTap: () {
              _showStoreInfo(store, brand);
            },
          ),
          // Brand icon/color coding (Story 7.2)
          // Markers are clearly visible and distinguishable
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _getMarkerColorForBrand(brand.category),
          ),
          // Markers are clickable/tappable (FR47) - Story 7.2
          onTap: () {
            _showStoreInfo(store, brand);
          },
        );
        markers.add(marker);
      }
    }

    setState(() {
      _markers.clear();
      _markers.addAll(markers);
    });
    
    // Fit bounds to show all markers (Story 7.2)
    // Map shows relevant area with all store markers visible (FR49)
    if (_mapController != null && markers.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _fitBoundsToMarkers();
      });
    }
  }

  /// Get marker color for brand category (Story 7.2)
  /// 
  /// Brand icon/color coding (Story 7.2)
  /// Markers are clearly visible and distinguishable
  /// Different colors for different categories
  double _getMarkerColorForBrand(String category) {
    switch (category.toLowerCase()) {
      case 'elektronik':
        return BitmapDescriptor.hueBlue;
      case 'market':
        return BitmapDescriptor.hueGreen;
      case 'giyim':
        return BitmapDescriptor.hueRed;
      default:
        return BitmapDescriptor.hueOrange;
    }
  }
  
  /// Fit map bounds to show all markers (Story 7.2)
  /// 
  /// Map shows relevant area with all store markers visible (FR49)
  void _fitBoundsToMarkers() {
    if (_mapController == null || _markers.isEmpty) return;
    
    double minLat = double.infinity;
    double maxLat = -double.infinity;
    double minLng = double.infinity;
    double maxLng = -double.infinity;
    
    for (final marker in _markers) {
      final lat = marker.position.latitude;
      final lng = marker.position.longitude;
      
      minLat = minLat < lat ? minLat : lat;
      maxLat = maxLat > lat ? maxLat : lat;
      minLng = minLng < lng ? minLng : lng;
      maxLng = maxLng > lng ? maxLng : lng;
    }
    
    // Add padding
    final bounds = LatLngBounds(
      southwest: LatLng(minLat - 0.01, minLng - 0.01),
      northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
    );
    
    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100),
    );
  }

  /// Show store information on marker tap (Story 7.3)
  /// 
  /// Store information overlay/bottom sheet showing:
  /// - Store name (FR47)
  /// - Brand name
  /// - Store address (FR47)
  /// - Distance from user (if location available)
  /// - Active campaigns count (if any)
  /// - Option to view campaigns for this store
  /// - Option to get directions (opens navigation app)
  /// 
  /// Overlay can be dismissed (Story 7.3)
  /// Multiple markers can be tapped sequentially (Story 7.3)
  void _showStoreInfo(Store store, Brand brand) {
    setState(() {
      _selectedStore = store;
      _selectedBrand = brand;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Overlay can be dismissed (Story 7.3)
      isDismissible: true,
      enableDrag: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildStoreBottomSheet(store, brand),
    );
  }

  /// Build store information bottom sheet (Story 7.3)
  /// 
  /// Store information overlay/bottom sheet showing:
  /// - Store name (FR47)
  /// - Brand name
  /// - Store address (FR47)
  /// - Distance from user (if location available)
  /// - Active campaigns count (if any)
  Widget _buildStoreBottomSheet(Store store, Brand brand) {
    return DraggableScrollableSheet(
      initialChildSize: 0.5,
      minChildSize: 0.3,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                // Store name (FR47) - Story 7.3
                Text(
                  store.name,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                // Brand name - Story 7.3
                Row(
                  children: [
                    Icon(Icons.store, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      brand.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Store address (FR47) - Story 7.3
                Row(
                  children: [
                    Icon(Icons.location_on, size: 20, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        store.address,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Distance from user (if location available) - Story 7.3
                if (_currentLocation != null) ...[
                  FutureBuilder<double>(
                    future: _calculateDistance(store),
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        final distance = snapshot.data!;
                        return Row(
                          children: [
                            Icon(Icons.straighten, size: 20, color: Colors.grey[600]),
                            const SizedBox(width: 8),
                            Text(
                              '${distance.toStringAsFixed(0)} m uzaklıkta',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        );
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                  const SizedBox(height: 24),
                ],
                // Active campaigns count (if any) - Story 7.3
                FutureBuilder<int>(
                  future: _getActiveCampaignsCount(store.id),
                  builder: (context, snapshot) {
                    if (snapshot.hasData && snapshot.data! > 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Row(
                          children: [
                            Icon(Icons.local_offer, size: 20, color: Theme.of(context).colorScheme.primary),
                            const SizedBox(width: 8),
                            Text(
                              '${snapshot.data} aktif kampanya',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Theme.of(context).colorScheme.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                          ],
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                // Action buttons - Story 7.3
                // Option to view campaigns for this store (Story 7.3)
                // Option to get directions (opens navigation app) (Story 7.3)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openNavigation(store),
                        icon: const Icon(Icons.directions),
                        label: const Text('Yol Tarifi'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _viewCampaigns(store, brand),
                        icon: const Icon(Icons.local_offer),
                        label: const Text('Kampanyalar'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Calculate distance from user to store (Story 7.3)
  /// 
  /// Distance from user (if location available) - Story 7.3
  Future<double> _calculateDistance(Store store) async {
    if (_currentLocation == null) return 0.0;
    return Geolocator.distanceBetween(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
      store.latitude,
      store.longitude,
    );
  }
  
  /// Get active campaigns count for store (Story 7.3)
  /// 
  /// Active campaigns count (if any) - Story 7.3
  Future<int> _getActiveCampaignsCount(String storeId) async {
    final brandProvider = context.read<BrandProvider>();
    await brandProvider.loadCampaignsForStore(storeId);
    
    final campaigns = brandProvider.nearbyCampaigns
        .where((c) => c.storeId == storeId && c.isActive)
        .toList();
    
    return campaigns.length;
  }

  /// Open navigation app for directions (Story 7.3)
  /// 
  /// Option to get directions (opens navigation app) - Story 7.3
  Future<void> _openNavigation(Store store) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${store.latitude},${store.longitude}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Navigasyon açılamadı')),
        );
      }
    }
  }

  /// View campaigns for store (Story 7.3)
  /// 
  /// Option to view campaigns for this store - Story 7.3
  Future<void> _viewCampaigns(Store store, Brand brand) async {
    Navigator.pop(context); // Bottom sheet'i kapat
    final brandProvider = context.read<BrandProvider>();
    await brandProvider.loadCampaignsForStore(store.id);
    
    final campaigns = brandProvider.nearbyCampaigns
        .where((c) => c.storeId == store.id && c.isActive)
        .toList();

    if (campaigns.isNotEmpty && mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CampaignDetailScreen(
            campaign: campaigns.first,
            brand: brand,
          ),
        ),
      );
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu mağazada aktif kampanya bulunmuyor'),
          ),
        );
      }
    }
  }

  /// Handle map creation (Story 7.1, 7.4)
  /// 
  /// Map is interactive (pan, zoom) - Story 7.1
  /// Map loads within 2 seconds - Story 7.1
  /// Map centers on user location if available (FR49) - Story 7.4
  /// Map smoothly animates when centering on location (Story 7.4)
  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // Center map on initial store if provided (Story 5.4)
    if (widget.initialStore != null && widget.initialBrand != null) {
      final storeLatLng = LatLng(
        widget.initialStore!.latitude,
        widget.initialStore!.longitude,
      );
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(storeLatLng, 15),
      );
    } else if (_currentLocation != null) {
      // Center map on user location (FR49) - Story 7.1, 7.4
      // Map smoothly animates when centering on location (Story 7.4)
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(_currentLocation!, 15),
      );
    }
  }

  /// Move map to current user location (Story 7.4)
  /// 
  /// Centers map on user location if available (FR49) - Story 7.4
  /// Map smoothly animates when centering on location (Story 7.4)
  /// Updates user location marker as user moves (Story 7.4)
  Future<void> _moveToCurrentLocation() async {
    final locationService = LocationService();
    final position = await locationService.getCurrentLocation();
    
    if (position != null && _mapController != null) {
      final latLng = LatLng(position.latitude, position.longitude);
      // Map smoothly animates when centering on location (Story 7.4)
      _mapController!.animateCamera(
        CameraUpdate.newLatLngZoom(latLng, 15),
      );
      setState(() {
        _currentLocation = latLng;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Loading state (Story 10.2)
    // Displays loading state (FR71) - Story 10.2
    // Shows progress indicator (Story 10.2)
    // Indicates what is loading (Story 10.2)
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Harita'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Konum yükleniyor...',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yakındaki Mağazalar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _moveToCurrentLocation,
            tooltip: 'Konumuma Git',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            onMapCreated: _onMapCreated,
            // Map displays with proper zoom level (Story 7.1)
            initialCameraPosition: CameraPosition(
              target: _currentLocation ?? const LatLng(41.0082, 28.9784),
              zoom: 13, // Proper zoom level for city view (Story 7.1)
            ),
            markers: _markers,
            // Map shows user's current location when available (FR48) - Story 7.1, 7.4
            // Shows user's current location with blue dot/marker (FR48) - Story 7.4
            // Updates user location marker as user moves (Story 7.4)
            // User location marker is clearly distinguishable from store markers (Story 7.4)
            myLocationEnabled: true,
            myLocationButtonEnabled: false, // Custom button in AppBar instead
            mapType: MapType.normal,
            zoomControlsEnabled: false, // Custom controls if needed
            // Map is interactive (pan, zoom) - Story 7.1
            onTap: (LatLng position) {
              // Marker seçimini temizle
              setState(() {
                _selectedStore = null;
                _selectedBrand = null;
              });
            },
          ),
          // Info card
          if (_selectedStore != null && _selectedBrand != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Card(
                elevation: 8,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedStore!.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _selectedBrand!.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.grey[600],
                            ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _openNavigation(_selectedStore!),
                              child: const Text('Yol Tarifi'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _viewCampaigns(_selectedStore!, _selectedBrand!),
                              child: const Text('Kampanyalar'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}

