import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/brand.dart';
import '../models/campaign.dart';
import '../services/brand_service.dart';
import '../services/location_service.dart';
import '../utils/error_handler.dart';

/// Brand Provider (Story 5.5)
/// 
/// Manages brand and campaign state with automatic expiration handling:
/// - Filters expired campaigns automatically (FR31)
/// - Shows only campaigns for selected brands (FR27)
/// - Periodic expiration checks (every 5 minutes) (Story 5.5)
/// - App resume expiration checks (Story 5.5)
class BrandProvider with ChangeNotifier {
  final BrandService _brandService = BrandService();
  final LocationService _locationService = LocationService();
  
  // Maximum distance for campaigns (5km = 5000 meters)
  static const double _maxCampaignDistanceMeters = 5000.0;
  
  // Periodic expiration check timer (Story 5.5)
  Timer? _expirationCheckTimer;

  List<Brand> _allBrands = [];
  List<Brand> _selectedBrands = [];
  List<Campaign> _nearbyCampaigns = [];
  bool _isLoading = false;
  String? _error;

  List<Brand> get allBrands => _allBrands;
  List<Brand> get selectedBrands => _selectedBrands;
  List<Campaign> get nearbyCampaigns => _nearbyCampaigns;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load brands (Story 10.1, 10.2, 10.5)
  /// 
  /// Handles network errors gracefully (Story 10.1)
  /// Displays user-friendly error messages (FR70) - Story 10.1
  /// Displays loading state (FR71) - Story 10.2
  /// Prevents duplicate requests while loading (Story 10.2)
  /// Handles concurrent operations gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> loadBrands() async {
    // Prevents duplicate requests while loading (Story 10.2, 10.5)
    // Handles concurrent operations gracefully (Story 10.5)
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _allBrands = await _brandService.getAllBrands();
      _selectedBrands = await _brandService.getSelectedBrandsData();
      _isLoading = false;
      notifyListeners();
    } catch (e, stackTrace) {
      // Handles error gracefully without crashing (Story 10.1, 10.5)
      // Provides context about what failed (Story 10.1, 10.5)
      // Logs errors for debugging (debugPrint) - Story 10.5
      ErrorHandler.logError(e, context: 'BrandProvider.loadBrands', stackTrace: stackTrace);
      _error = ErrorHandler.getUserFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleBrandSelection(String brandId) async {
    final selectedIds = await _brandService.getSelectedBrands();
    
    if (selectedIds.contains(brandId)) {
      selectedIds.remove(brandId);
    } else {
      selectedIds.add(brandId);
    }

    await _brandService.saveSelectedBrands(selectedIds);
    _selectedBrands = await _brandService.getSelectedBrandsData();
    notifyListeners();
  }

  bool isBrandSelected(String brandId) {
    return _selectedBrands.any((brand) => brand.id == brandId);
  }

  /// Load campaigns for store (Story 10.1)
  /// 
  /// Handles network errors gracefully (Story 10.1)
  /// Displays user-friendly error messages (FR70) - Story 10.1
  /// Campaigns filtered by distance (within 5km of user location)
  Future<void> loadCampaignsForStore(String storeId) async {
    try {
      final campaigns = await _brandService.getCampaignsForStore(storeId);
      // Filter by distance
      final filteredCampaigns = await _filterCampaignsByDistance(campaigns);
      _nearbyCampaigns = filteredCampaigns;
      _error = null;
      notifyListeners();
    } catch (e) {
      // Handles error gracefully without crashing (Story 10.1)
      _error = ErrorHandler.getUserFriendlyMessage(e);
      notifyListeners();
    }
  }

  /// Load campaigns for brand (Story 10.1)
  /// 
  /// Handles network errors gracefully (Story 10.1)
  /// Displays user-friendly error messages (FR70) - Story 10.1
  /// Campaigns filtered by distance (within 5km of user location)
  Future<void> loadCampaignsForBrand(String brandId) async {
    try {
      final campaigns = await _brandService.getCampaignsForBrand(brandId);
      // Filter by distance
      final filteredCampaigns = await _filterCampaignsByDistance(campaigns);
      _nearbyCampaigns = filteredCampaigns;
      _error = null;
      notifyListeners();
    } catch (e) {
      // Handles error gracefully without crashing (Story 10.1)
      _error = ErrorHandler.getUserFriendlyMessage(e);
      notifyListeners();
    }
  }

  /// Load campaigns for selected brands (Story 5.2, 10.2)
  /// 
  /// - Returns active campaigns for selected brands (FR26)
  /// - Campaigns filtered to show only those for selected brands (FR27)
  /// - Expired campaigns are automatically filtered out (FR31)
  /// - Campaigns filtered by distance (within 5km of user location)
  /// - Starts periodic expiration checks (Story 5.5)
  /// - Displays loading state (FR71) - Story 10.2
  /// - Prevents duplicate requests while loading (Story 10.2)
  Future<void> loadCampaignsForSelectedBrands() async {
    // Prevents duplicate requests while loading (Story 10.2)
    if (_isLoading) return;
    
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('\n🔄 KAMPANYA YÜKLEME BAŞLIYOR');
      debugPrint('📌 Seçili marka sayısı: ${_selectedBrands.length}');
      for (final brand in _selectedBrands) {
        debugPrint('   • ${brand.name} (id: ${brand.id})');
      }
      
      // Get campaigns for all selected brands
      final List<Campaign> allCampaigns = [];
      
      for (final brand in _selectedBrands) {
        debugPrint('\n📥 ${brand.name} markası için kampanyalar yükleniyor...');
        final campaigns = await _brandService.getCampaignsForBrand(brand.id);
        debugPrint('   ✅ ${campaigns.length} kampanya yüklendi');
        allCampaigns.addAll(campaigns);
      }

      debugPrint('\n📊 Toplam ${allCampaigns.length} kampanya yüklendi (tüm markalar)');

      // Filter campaigns by distance (within 5km of user location)
      final filteredCampaigns = await _filterCampaignsByDistance(allCampaigns);

      // Additional filter: Ensure campaigns are only for selected brands (FR27)
      // This is a safety check in case BrandService returns campaigns for other brands
      debugPrint('\n🔍 Marka filtresi kontrol ediliyor...');
      final selectedBrandIds = _selectedBrands.map((b) => b.id.toString()).toSet();
      debugPrint('   Seçili marka ID\'leri: ${selectedBrandIds.join(", ")}');
      
      final finalFilteredCampaigns = filteredCampaigns.where((campaign) {
        final campaignBrandId = campaign.brandId.toString();
        final isSelected = selectedBrandIds.contains(campaignBrandId);
        if (!isSelected) {
          debugPrint('   ⚠️  Kampanya atlandı (marka seçili değil): ${campaign.title} (brandId: $campaignBrandId)');
        }
        return isSelected;
      }).toList();

      debugPrint('   ✅ Marka filtresinden sonra: ${finalFilteredCampaigns.length} kampanya');

      // Expired campaigns are automatically filtered out by BrandService (FR31)
      _nearbyCampaigns = finalFilteredCampaigns;
      
      debugPrint('\n✅ KAMPANYA YÜKLEME TAMAMLANDI');
      debugPrint('📊 Sonuç: ${_nearbyCampaigns.length} kampanya gösterilecek\n');
      _isLoading = false;
      notifyListeners();
      
      // Start periodic expiration checks (Story 5.5)
      _startExpirationCheckTimer();
    } catch (e) {
      // Handles error gracefully without crashing (Story 10.1)
      // Displays user-friendly error messages (FR70) - Story 10.1
      _error = ErrorHandler.getUserFriendlyMessage(e);
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Filter campaigns by distance from user location
  /// 
  /// Only shows campaigns within 5km (5000 meters) of user's current location
  /// If location is not available, shows all campaigns (graceful degradation)
  Future<List<Campaign>> _filterCampaignsByDistance(List<Campaign> campaigns) async {
    debugPrint('\n═══════════════════════════════════════════════════════════');
    debugPrint('📍 KAMPANYA FİLTRELEME BAŞLIYOR');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📊 Toplam kampanya sayısı: ${campaigns.length}');
    
    // Try to get user's current location (update if needed)
    var userPosition = _locationService.currentPosition;
    
    // If location not available, try to get it (only if permission is granted)
    if (userPosition == null) {
      try {
        // Check if we have permission first
        final hasPermission = await _locationService.hasForegroundPermission();
        if (hasPermission) {
          debugPrint('🔍 Konum izni var, konum alınıyor...');
          userPosition = await _locationService.getCurrentLocation();
          if (userPosition != null) {
            debugPrint('✅ Konum alındı: ${userPosition.latitude}, ${userPosition.longitude}');
          } else {
            debugPrint('❌ Konum alınamadı (izin var ama konum alınamadı)');
          }
        } else {
          debugPrint('⚠️ Konum izni yok, tüm kampanyalar gösterilecek');
        }
      } catch (e) {
        debugPrint('❌ Konum alınamadı: $e');
      }
    } else {
      debugPrint('💾 Cached konum kullanılıyor: ${userPosition.latitude}, ${userPosition.longitude}');
    }
    
    // If location still not available, return all campaigns (graceful degradation)
    if (userPosition == null) {
      debugPrint('⚠️ Konum bilgisi yok, tüm kampanyalar gösteriliyor (${campaigns.length} kampanya)');
      debugPrint('═══════════════════════════════════════════════════════════\n');
      return campaigns;
    }

    debugPrint('📍 Kullanıcı konumu: ${userPosition.latitude}, ${userPosition.longitude}');
    debugPrint('📏 Maksimum mesafe: 5km (5000m)');
    debugPrint('───────────────────────────────────────────────────────────\n');

    // Get all brands to find stores
    final allBrands = await _brandService.getAllBrands();
    debugPrint('🏪 Toplam ${allBrands.length} marka yüklendi');
    
    // Filter campaigns by distance
    final nearbyCampaigns = <Campaign>[];
    final filteredCampaigns = <String>[]; // Filtrelenen kampanyalar ve nedenleri
    
    for (int i = 0; i < campaigns.length; i++) {
      final campaign = campaigns[i];
      final brandIdStr = campaign.brandId.toString();
      final storeIdStr = campaign.storeId.toString();
      
      debugPrint('───────────────────────────────────────────────────────────');
      debugPrint('📋 Kampanya ${i + 1}/${campaigns.length}: ${campaign.title}');
      debugPrint('   ID: ${campaign.id}');
      debugPrint('   Marka ID: $brandIdStr');
      debugPrint('   Mağaza ID: $storeIdStr');
      
      // Check if this is an all-stores campaign (storeId is '*' or empty)
      final isAllStoresCampaign = storeIdStr == '*' || storeIdStr.isEmpty;
      
      if (isAllStoresCampaign) {
        debugPrint('   Tip: Tüm mağazalar kampanyası (*)');
      } else {
        debugPrint('   Tip: Belirli mağaza kampanyası');
      }
      
      Store? store;
      double? distance;
      
      if (isAllStoresCampaign) {
        // For all-stores campaigns, find the brand and check the nearest store
        Brand? brand;
        for (final b in allBrands) {
          if (b.id == brandIdStr || b.id.toString() == brandIdStr) {
            brand = b;
            break;
          }
        }
        
        if (brand == null || brand.stores.isEmpty) {
          debugPrint('   ❌ FİLTRELENDİ: Marka bulunamadı veya mağazası yok (brandId: $brandIdStr)');
          filteredCampaigns.add('${campaign.title} - Marka bulunamadı');
          continue;
        }
        
        debugPrint('   ✅ Marka bulundu: ${brand.name} (${brand.stores.length} mağaza)');
        
        // Check city filter for all-stores campaigns
        if (campaign.cities != null && campaign.cities!.isNotEmpty) {
          // Check if any store of this brand is in the allowed cities
          final hasStoreInAllowedCity = brand.stores.any((s) {
            if (s.city == null || s.city!.isEmpty) return false;
            return campaign.cities!.any((city) => 
              s.city!.toLowerCase().trim() == city.toLowerCase().trim());
          });
          
          if (!hasStoreInAllowedCity) {
            debugPrint('   ❌ FİLTRELENDİ: Şehir filtresi - Markanın hiçbir mağazası izin verilen şehirlerde değil');
            debugPrint('      İzin verilen şehirler: ${campaign.cities!.join(", ")}');
            filteredCampaigns.add('${campaign.title} - Şehir filtresi (${campaign.cities!.join(", ")})');
            continue;
          }
        }
        
        // Find the nearest store for this brand (within allowed cities if specified)
        double minDistance = double.infinity;
        Store? nearestStore;
        int checkedStores = 0;
        
        debugPrint('   🔍 En yakın mağaza aranıyor...');
        for (final s in brand.stores) {
          // Skip stores not in allowed cities if campaign has city filter
          if (campaign.cities != null && campaign.cities!.isNotEmpty) {
            if (s.city == null || s.city!.isEmpty) {
              debugPrint('      ⏭️  Mağaza atlandı (şehir bilgisi yok): ${s.name}');
              continue;
            }
            final isInAllowedCity = campaign.cities!.any((city) => 
              s.city!.toLowerCase().trim() == city.toLowerCase().trim());
            if (!isInAllowedCity) {
              debugPrint('      ⏭️  Mağaza atlandı (şehir uyumsuz): ${s.name} (${s.city})');
              continue;
            }
          }
          
          // Skip stores with invalid coordinates
          if (s.latitude == 0.0 || s.longitude == 0.0) {
            debugPrint('      ⏭️  Mağaza atlandı (geçersiz koordinatlar): ${s.name} (${s.latitude}, ${s.longitude})');
            continue;
          }
          
          checkedStores++;
          final dist = _locationService.calculateDistance(
            userPosition.latitude,
            userPosition.longitude,
            s.latitude,
            s.longitude,
          );
          
          debugPrint('      📍 ${s.name}: ${(dist / 1000).toStringAsFixed(2)}km (${s.latitude}, ${s.longitude})');
          
          if (dist < minDistance) {
            minDistance = dist;
            nearestStore = s;
          }
        }
        
        debugPrint('   📊 Kontrol edilen mağaza sayısı: $checkedStores');
        
        if (nearestStore == null) {
          debugPrint('   ❌ FİLTRELENDİ: En yakın mağaza bulunamadı (brandId: $brandIdStr)');
          filteredCampaigns.add('${campaign.title} - En yakın mağaza bulunamadı');
          continue;
        }
        
        store = nearestStore;
        distance = minDistance;
        
        debugPrint('   ✅ En yakın mağaza bulundu: ${store.name} (id: ${store.id})');
        if (store.city != null) {
          debugPrint('   🏙️  Mağaza şehri: ${store.city}');
        }
        debugPrint('   📏 Mesafe: ${(distance / 1000).toStringAsFixed(2)}km (${distance.toStringAsFixed(0)}m)');
      } else {
        // For specific store campaigns, find the exact store
        for (final brand in allBrands) {
          try {
            store = brand.stores.firstWhere((s) => 
              s.id == storeIdStr || s.id.toString() == storeIdStr);
            break;
          } catch (e) {
            // Store not found in this brand, continue searching
            continue;
          }
        }
        
        // If store not found, skip this campaign
        if (store == null) {
          debugPrint('   ❌ FİLTRELENDİ: Mağaza bulunamadı (storeId: $storeIdStr)');
          filteredCampaigns.add('${campaign.title} - Mağaza bulunamadı ($storeIdStr)');
          continue;
        }
        
        debugPrint('   ✅ Mağaza bulundu: ${store.name} (id: ${store.id})');
        
        // Check for invalid coordinates
        if (store.latitude == 0.0 || store.longitude == 0.0) {
          debugPrint('   ❌ FİLTRELENDİ: Mağaza geçersiz koordinatlara sahip (${store.latitude}, ${store.longitude})');
          filteredCampaigns.add('${campaign.title} - Geçersiz koordinatlar');
          continue;
        }
        
        // Check city filter for specific store campaigns
        if (campaign.cities != null && campaign.cities!.isNotEmpty) {
          if (store.city == null || store.city!.isEmpty) {
            debugPrint('   ❌ FİLTRELENDİ: Şehir filtresi - Mağazanın şehir bilgisi yok');
            debugPrint('      İzin verilen şehirler: ${campaign.cities!.join(", ")}');
            filteredCampaigns.add('${campaign.title} - Şehir bilgisi yok');
            continue;
          }
          
          final storeCity = store.city!; // Non-null after check above
          final isInAllowedCity = campaign.cities!.any((city) => 
            storeCity.toLowerCase().trim() == city.toLowerCase().trim());
          
          if (!isInAllowedCity) {
            debugPrint('   ❌ FİLTRELENDİ: Şehir filtresi - Mağaza şehri ($storeCity) izin verilen şehirlerde değil');
            debugPrint('      İzin verilen şehirler: ${campaign.cities!.join(", ")}');
            filteredCampaigns.add('${campaign.title} - Şehir uyumsuz ($storeCity)');
            continue;
          }
          
          debugPrint('   ✅ Şehir filtresi geçti: $storeCity');
        }
        
        // Calculate distance from user to store
        distance = _locationService.calculateDistance(
          userPosition.latitude,
          userPosition.longitude,
          store.latitude,
          store.longitude,
        );
        
        debugPrint('   📍 Mağaza konumu: ${store.latitude}, ${store.longitude}');
        debugPrint('   📏 Mesafe: ${(distance / 1000).toStringAsFixed(2)}km (${distance.toStringAsFixed(0)}m)');
      }
      
      // Only include campaigns within 5km
      if (distance != null && distance <= _maxCampaignDistanceMeters) {
        nearbyCampaigns.add(campaign);
        debugPrint('   ✅ KAMPANYA GÖSTERİLECEK (5km içinde)');
      } else if (distance != null) {
        debugPrint('   ❌ FİLTRELENDİ: Çok uzak (${(distance / 1000).toStringAsFixed(2)}km > 5km)');
        filteredCampaigns.add('${campaign.title} - Çok uzak (${(distance / 1000).toStringAsFixed(2)}km)');
      } else {
        debugPrint('   ❌ FİLTRELENDİ: Mesafe hesaplanamadı');
        filteredCampaigns.add('${campaign.title} - Mesafe hesaplanamadı');
      }
    }
    
    debugPrint('\n═══════════════════════════════════════════════════════════');
    debugPrint('📊 FİLTRELEME SONUÇLARI');
    debugPrint('═══════════════════════════════════════════════════════════');
    debugPrint('📥 Toplam kampanya: ${campaigns.length}');
    debugPrint('✅ Gösterilecek kampanya: ${nearbyCampaigns.length}');
    debugPrint('❌ Filtrelenen kampanya: ${filteredCampaigns.length}');
    
    if (nearbyCampaigns.isNotEmpty) {
      debugPrint('\n✅ GÖSTERİLECEK KAMPANYALAR:');
      for (final campaign in nearbyCampaigns) {
        debugPrint('   • ${campaign.title} (${campaign.brandId})');
      }
    }
    
    if (filteredCampaigns.isNotEmpty) {
      debugPrint('\n❌ FİLTRELENEN KAMPANYALAR:');
      for (final filtered in filteredCampaigns) {
        debugPrint('   • $filtered');
      }
    }
    
    debugPrint('═══════════════════════════════════════════════════════════\n');
    
    return nearbyCampaigns;
  }

  /// Check and filter expired campaigns (Story 5.5)
  /// 
  /// Removes expired campaigns from display immediately
  /// Called on: initial load, app resume, periodic refresh
  void _checkExpiredCampaigns() {
    final beforeCount = _nearbyCampaigns.length;
    
    // Filter out expired campaigns (FR31) - Story 5.5
    _nearbyCampaigns = _nearbyCampaigns.where((campaign) => campaign.isActive).toList();
    
    final afterCount = _nearbyCampaigns.length;
    
    // Only notify listeners if campaigns were removed
    if (beforeCount != afterCount) {
      notifyListeners();
    }
  }

  /// Start periodic expiration check timer (Story 5.5)
  /// 
  /// Checks for expired campaigns every 5 minutes when app is active
  void _startExpirationCheckTimer() {
    // Cancel existing timer if any
    _expirationCheckTimer?.cancel();
    
    // Periodic refresh (every 5 minutes when app active) - Story 5.5
    _expirationCheckTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      _checkExpiredCampaigns();
    });
  }

  /// Stop periodic expiration check timer (Story 5.5)
  void _stopExpirationCheckTimer() {
    _expirationCheckTimer?.cancel();
    _expirationCheckTimer = null;
  }

  /// Handle app resume - check expired campaigns and sync (Story 5.5, 5.6)
  /// 
  /// Called when app resumes from background
  /// Campaign expiration is checked on app resume
  /// Syncs campaign data when online (Story 5.6)
  Future<void> onAppResume() async {
    // Check expired campaigns on app resume (Story 5.5)
    _checkExpiredCampaigns();
    
    // Sync campaign data when online (Story 5.6)
    // When app comes back online: syncs campaign data (FR68)
    try {
      await _brandService.syncCampaignData();
      
      // Reload campaigns to get latest data
      if (_selectedBrands.isNotEmpty) {
        await loadCampaignsForSelectedBrands();
      }
    } catch (e) {
      // If sync fails (offline), use cached data (FR67)
      // Functions normally with cached data (FR67) - Story 5.6
      if (_selectedBrands.isNotEmpty) {
        await loadCampaignsForSelectedBrands();
      }
    }
  }

  @override
  void dispose() {
    // Stop timer when provider is disposed (Story 5.5)
    _stopExpirationCheckTimer();
    super.dispose();
  }
}

