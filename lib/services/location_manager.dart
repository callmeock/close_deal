import 'package:flutter/foundation.dart';
import '../models/brand.dart';
import '../services/location_service.dart';
import '../services/brand_service.dart';

class LocationManager {
  static final LocationManager _instance = LocationManager._internal();
  factory LocationManager() => _instance;
  LocationManager._internal();

  final LocationService _locationService = LocationService();
  final BrandService _brandService = BrandService();
  
  bool _isMonitoring = false;

  /// Initialize location manager (Story 4.1)
  /// Checks permissions and starts monitoring if available
  /// Does NOT request permissions - permissions should be requested on permission screens
  Future<void> initialize() async {
    // Only check if permission is already granted, don't request (Story 4.1)
    // Permissions should be requested on the permission screens, not at app startup
    final hasPermission = await _locationService.hasForegroundPermission();
    if (!hasPermission) {
      debugPrint('Konum izni henüz verilmedi - izin ekranında istenecek');
      return;
    }

    // Get current location and cache it
    await _locationService.getCurrentLocation();

    // Start monitoring selected brand stores
    await startMonitoring();
  }

  /// Start monitoring selected brand stores (Story 4.3, 4.6)
  /// 
  /// Starts background location monitoring (FR19)
  /// Monitors proximity to stores of selected brands (FR19)
  /// Stops monitoring when no brands selected
  /// 
  /// Story 4.6: Updates monitoring to include new brand stores (FR23)
  /// No location monitoring occurs when no brands selected
  Future<void> startMonitoring() async {
    // If already monitoring, stop first to refresh (Story 4.6)
    // This ensures monitoring list is updated with current brand selection
    if (_isMonitoring) {
      await stopMonitoring();
    }

    try {
      final selectedBrands = await _brandService.getSelectedBrandsData();
      
      // Stop monitoring when no brands selected (Story 4.3)
      if (selectedBrands.isEmpty) {
        debugPrint('Seçili marka yok, izleme başlatılamadı');
        await stopMonitoring();
        return;
      }

      // Collect all stores from selected brands
      // Monitors proximity to stores of selected brands (FR19)
      final allStores = <Store>[];
      for (final brand in selectedBrands) {
        allStores.addAll(brand.stores);
      }

      if (allStores.isEmpty) {
        debugPrint('İzlenecek mağaza yok');
        await stopMonitoring();
        return;
      }

      // Start background location monitoring (FR19) - Story 4.3
      await _locationService.startMonitoringStores(allStores);
      _isMonitoring = true;
      
      debugPrint('${allStores.length} mağaza için konum izleme başlatıldı');
    } catch (e) {
      debugPrint('Konum izleme başlatılamadı: $e');
    }
  }

  Future<void> stopMonitoring() async {
    if (!_isMonitoring) return;
    
    await _locationService.stopMonitoring();
    _isMonitoring = false;
    debugPrint('Konum izleme durduruldu');
  }

  /// Refresh location monitoring (Story 4.6)
  /// 
  /// Updates location monitoring when brand selection changes (FR23)
  /// Stops monitoring stores for deselected brands
  /// Starts monitoring stores for newly selected brands
  /// Maintains efficient monitoring (doesn't duplicate monitoring)
  /// 
  /// Update happens immediately (<1 second)
  /// No location monitoring occurs when no brands selected
  Future<void> refreshMonitoring() async {
    // Stop current monitoring
    await stopMonitoring();
    
    // Start monitoring with updated brand selection
    // This will include new brand stores and exclude deselected brands (FR23)
    await startMonitoring();
  }

  bool get isMonitoring => _isMonitoring;
}

