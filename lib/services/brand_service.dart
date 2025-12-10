import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/brand.dart';
import '../models/campaign.dart';
import '../utils/error_handler.dart';
import 'google_sheets_service.dart';

/// Brand Service (Story 5.6)
/// 
/// Manages brand and campaign data with offline caching:
/// - Brand and store data cached locally (FR65)
/// - Campaign data cached locally (FR66)
/// - Cache persists across app sessions (Story 5.6)
/// - Offline support with cached data (FR67)
class BrandService {
  static final BrandService _instance = BrandService._internal();
  factory BrandService() => _instance;
  BrandService._internal();
  
  // Cache keys for SharedPreferences (Story 5.6)
  static const String _keyBrandsCache = 'cached_brands';
  static const String _keyCampaignsCache = 'cached_campaigns';
  static const String _keyCacheTimestamp = 'cache_timestamp';

  // Google Sheets IDs - Her sheet ayrı bir dosya
  // Set to null to use hardcoded data instead
  static const String? _googleSheetIdBrands = '12nKtr0agz4byZ7Rdk1PbK6wciRRAAynyhhpEvZ6OTwA';
  static const String? _googleSheetIdStores = '1yNka23ezp8EXe32dmTeF_WZkc-NMs3x-dbgU4xVlHeM';
  static const String? _googleSheetIdCampaigns = '1H0ppD42YruEPY_tp0MmmR-PpYYzo-oVvwCLsAu4O84s';

  final GoogleSheetsService _sheetsService = GoogleSheetsService();

  // Demo veriler - gerçek uygulamada API'den gelecek
  // Story 3.1: Hardcoded demo brands (Teknosa, MediaMarkt, Migros, CarrefourSA, Zara)
  // Changed from final to allow cache loading (Story 10.5)
  // If Google Sheets is configured, this will be empty and data will be fetched from Google Sheets
  List<Brand> _allBrands = _googleSheetIdBrands != null ? [] : [
    Brand(
      id: '1',
      name: 'Teknosa',
      logoUrl: '',
      category: 'Elektronik',
      stores: [
        Store(
          id: '1-1',
          brandId: '1',
          name: 'Teknosa Kadıköy',
          latitude: 40.9900,
          longitude: 29.0200,
          address: 'Kadıköy, İstanbul',
        ),
        Store(
          id: '1-2',
          brandId: '1',
          name: 'Teknosa Beşiktaş',
          latitude: 41.0420,
          longitude: 29.0080,
          address: 'Beşiktaş, İstanbul',
        ),
      ],
    ),
    Brand(
      id: '2',
      name: 'MediaMarkt',
      logoUrl: '',
      category: 'Elektronik',
      stores: [
        Store(
          id: '2-1',
          brandId: '2',
          name: 'MediaMarkt Kadıköy',
          latitude: 40.9920,
          longitude: 29.0220,
          address: 'Kadıköy, İstanbul',
        ),
        Store(
          id: '2-2',
          brandId: '2',
          name: 'MediaMarkt Şişli',
          latitude: 41.0600,
          longitude: 28.9870,
          address: 'Şişli, İstanbul',
        ),
      ],
    ),
    Brand(
      id: '3',
      name: 'Migros',
      logoUrl: '',
      category: 'Market',
      stores: [
        Store(
          id: '3-1',
          brandId: '3',
          name: 'Migros Kadıköy',
          latitude: 40.9920,
          longitude: 29.0220,
          address: 'Kadıköy, İstanbul',
        ),
        Store(
          id: '3-2',
          brandId: '3',
          name: 'Migros Beşiktaş',
          latitude: 41.0400,
          longitude: 29.0100,
          address: 'Beşiktaş, İstanbul',
        ),
      ],
    ),
    Brand(
      id: '4',
      name: 'CarrefourSA',
      logoUrl: '',
      category: 'Market',
      stores: [
        Store(
          id: '4-1',
          brandId: '4',
          name: 'CarrefourSA Kadıköy',
          latitude: 40.9900,
          longitude: 29.0200,
          address: 'Kadıköy, İstanbul',
        ),
        Store(
          id: '4-2',
          brandId: '4',
          name: 'CarrefourSA Şişli',
          latitude: 41.0620,
          longitude: 28.9850,
          address: 'Şişli, İstanbul',
        ),
      ],
    ),
    Brand(
      id: '5',
      name: 'Zara',
      logoUrl: '',
      category: 'Giyim',
      stores: [
        Store(
          id: '5-1',
          brandId: '5',
          name: 'Zara Kadıköy',
          latitude: 40.9880,
          longitude: 29.0180,
          address: 'Kadıköy, İstanbul',
        ),
        Store(
          id: '5-2',
          brandId: '5',
          name: 'Zara Nişantaşı',
          latitude: 41.0500,
          longitude: 28.9800,
          address: 'Nişantaşı, İstanbul',
        ),
      ],
    ),
  ];

  List<Campaign> _campaigns = [];
  bool _isInitialized = false;

  /// Initialize service and load cached data (Story 5.6)
  /// 
  /// Loads cached brands and campaigns from SharedPreferences
  /// If Google Sheets is configured, skip brands cache (will fetch fresh data)
  /// Called once on first access
  Future<void> _initialize() async {
    if (_isInitialized) return;
    
    // If Google Sheets is configured, don't load brands cache (will fetch fresh data)
    if (_googleSheetIdBrands != null && _googleSheetIdStores != null) {
      debugPrint('Google Sheets yapılandırılmış, brands cache atlanıyor - fresh data çekilecek');
    } else {
      // Load cached brands (FR65) - Story 5.6 (only if not using Google Sheets)
      await _loadCachedBrands();
    }
    
    // Load cached campaigns (FR66) - Story 5.6
    await _loadCachedCampaigns();
    
    _isInitialized = true;
  }

  /// Load cached brands from SharedPreferences (Story 5.6, 10.5)
  /// 
  /// Brand and store data cached locally (FR65)
  /// Handles invalid data formats gracefully (Story 10.5)
  /// Handles missing required fields gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> _loadCachedBrands() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final brandsJson = prefs.getString(_keyBrandsCache);
      
      if (brandsJson != null) {
        try {
          // Handle invalid data formats (Story 10.5)
          final List<dynamic> decoded = json.decode(brandsJson);
          // Handle missing required fields gracefully (Story 10.5)
          final List<Brand> loadedBrands = [];
          for (var brandData in decoded) {
            try {
              if (brandData is Map<String, dynamic>) {
                loadedBrands.add(Brand.fromJson(brandData));
              }
            } catch (e) {
              // Log error for debugging (Story 10.5)
              ErrorHandler.logError(e, context: 'BrandService._loadCachedBrands - Invalid brand data');
            }
          }
          // Only use cached brands if we successfully loaded at least some
          if (loadedBrands.isNotEmpty) {
            _allBrands = loadedBrands;
          }
        } catch (e) {
          // Handle invalid data formats (Story 10.5)
          // Log error for debugging (Story 10.5)
          ErrorHandler.logError(e, context: 'BrandService._loadCachedBrands - JSON parse error');
        }
      }
      
      // Save brands to cache for future offline access (Story 5.6)
      await _saveBrandsCache();
    } catch (e) {
      // If cache load fails, use hardcoded brands and save to cache
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'BrandService._loadCachedBrands');
      await _saveBrandsCache();
    }
  }

  /// Save brands to cache (Story 5.6, 10.5)
  /// 
  /// Brand and store data cached locally (FR65)
  /// Handles memory constraints gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> _saveBrandsCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Handle memory constraints (Story 10.5) - limit cache size
      final brandsToCache = _allBrands.length > 100 ? _allBrands.take(100).toList() : _allBrands;
      final brandsJson = json.encode(brandsToCache.map((b) => b.toJson()).toList());
      await prefs.setString(_keyBrandsCache, brandsJson);
    } catch (e) {
      // Cache save failed, continue with in-memory data
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'BrandService._saveBrandsCache');
    }
  }

  /// Load cached campaigns from SharedPreferences (Story 5.6, 10.5)
  /// 
  /// Campaign data cached locally (FR66)
  /// Cache persists across app sessions
  /// Handles invalid data formats gracefully (Story 10.5)
  /// Handles missing required fields gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> _loadCachedCampaigns() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final campaignsJson = prefs.getString(_keyCampaignsCache);
      
      if (campaignsJson != null) {
        try {
          // Handle invalid data formats (Story 10.5)
          final List<dynamic> decoded = json.decode(campaignsJson);
          // Handle missing required fields gracefully (Story 10.5)
          final List<Campaign> loadedCampaigns = [];
          for (var campaignData in decoded) {
            try {
              if (campaignData is Map<String, dynamic>) {
                loadedCampaigns.add(Campaign.fromJson(campaignData));
              }
            } catch (e) {
              // Log error for debugging (Story 10.5)
              ErrorHandler.logError(e, context: 'BrandService._loadCachedCampaigns - Invalid campaign data');
            }
          }
          _campaigns = loadedCampaigns;
        } catch (e) {
          // Handle invalid data formats (Story 10.5)
          // Log error for debugging (Story 10.5)
          ErrorHandler.logError(e, context: 'BrandService._loadCachedCampaigns - JSON parse error');
        }
      }
    } catch (e) {
      // If cache load fails, campaigns will be initialized on first access
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'BrandService._loadCachedCampaigns');
    }
  }

  /// Save campaigns to cache (Story 5.6, 10.5)
  /// 
  /// Campaign data cached locally (FR66)
  /// Cache persists across app sessions
  /// Handles memory constraints gracefully (Story 10.5)
  /// Logs errors for debugging (debugPrint) - Story 10.5
  Future<void> _saveCampaignsCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      // Handle memory constraints (Story 10.5) - limit cache size
      final campaignsToCache = _campaigns.length > 500 ? _campaigns.take(500).toList() : _campaigns;
      final campaignsJson = json.encode(campaignsToCache.map((c) => c.toJson()).toList());
      await prefs.setString(_keyCampaignsCache, campaignsJson);
      await prefs.setInt(_keyCacheTimestamp, DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      // Cache save failed, continue with in-memory data
      // Log error for debugging (Story 10.5)
      ErrorHandler.logError(e, context: 'BrandService._saveCampaignsCache');
    }
  }

  Future<List<Brand>> getAllBrands() async {
    // Initialize and load cache if needed (Story 5.6)
    await _initialize();
    
    // Google Sheets kullanılıyorsa verileri oradan çek (cache'i atla)
    if (_googleSheetIdBrands != null && _googleSheetIdStores != null) {
      try {
        debugPrint('Google Sheets\'ten markalar yükleniyor...');
        
        // Brands ve stores'u paralel olarak çek
        final brandsFuture = _sheetsService.fetchBrands(
          sheetId: _googleSheetIdBrands!,
          sheetName: 'brands', // Sheet name (tab name)
        );
        final storesFuture = _sheetsService.fetchStores(
          sheetId: _googleSheetIdStores!,
          sheetName: 'stores', // Sheet name (tab name)
        );
        
        final results = await Future.wait([brandsFuture, storesFuture]);
        final brands = results[0] as List<Brand>;
        final stores = results[1] as List<Store>;
        
        debugPrint('Google Sheets\'ten ${brands.length} marka ve ${stores.length} mağaza çekildi');
        
        // Mağazaları markalara ekle
        final brandsWithStores = brands.map((brand) {
          final brandStores = stores.where((s) => s.brandId == brand.id).toList();
          return Brand(
            id: brand.id,
            name: brand.name,
            logoUrl: brand.logoUrl,
            category: brand.category,
            stores: brandStores,
          );
        }).toList();
        
        // Cache'e kaydet
        _allBrands = brandsWithStores;
        await _saveBrandsCache();
        
        debugPrint('Google Sheets\'ten ${brandsWithStores.length} marka yüklendi:');
        for (final brand in brandsWithStores) {
          debugPrint('  - ${brand.name} (id: ${brand.id}, kategori: ${brand.category})');
        }
        return brandsWithStores;
      } catch (e) {
        ErrorHandler.logError(e, context: 'BrandService.getAllBrands - Google Sheets');
        debugPrint('Google Sheets hatası: $e');
        debugPrint('Stack trace: ${StackTrace.current}');
        // Fallback: Try to load from cache or use hardcoded
        if (_allBrands.isNotEmpty) {
          debugPrint('Cache\'den ${_allBrands.length} marka döndürülüyor');
          return _allBrands;
        }
        debugPrint('Hardcoded veriler kullanılıyor');
      }
    }
    
    // If brands already loaded in memory (from cache or hardcoded), return them
    if (_allBrands.isNotEmpty) {
      debugPrint('Markalar cache\'den döndürülüyor (${_allBrands.length} marka)');
      for (final brand in _allBrands) {
        debugPrint('  - ${brand.name} (id: ${brand.id})');
      }
      return _allBrands;
    }
    
    // Fallback: Hardcoded brands (MVP)
    debugPrint('Hardcoded markalar döndürülüyor');
    return _allBrands;
  }

  Future<List<Brand>> getBrandsByCategory(String category) async {
    final brands = await getAllBrands();
    return brands.where((brand) => brand.category == category).toList();
  }

  Future<List<String>> getCategories() async {
    final brands = await getAllBrands();
    return brands.map((brand) => brand.category).toSet().toList();
  }

  /// Get campaigns for specific store (Story 5.1)
  /// 
  /// Returns active campaigns for store
  /// Expired campaigns are automatically filtered out (FR31)
  /// Loads from cache if available (Story 5.6)
  Future<List<Campaign>> getCampaignsForStore(String storeId) async {
    // Initialize and load cache if needed (Story 5.6)
    await _initialize();
    
    // Google Sheets kullanılıyorsa kampanyaları oradan çek
    if (_googleSheetIdCampaigns != null && _campaigns.isEmpty) {
      try {
        debugPrint('Google Sheets\'ten kampanyalar yükleniyor...');
        
        final campaigns = await _sheetsService.fetchCampaigns(
          sheetId: _googleSheetIdCampaigns!,
          sheetName: 'campaigns', // Sheet name (tab name)
        );
        
        // Cache'e kaydet
        _campaigns = campaigns;
        await _saveCampaignsCache();
        
        debugPrint('Google Sheets\'ten ${campaigns.length} kampanya yüklendi');
      } catch (e) {
        ErrorHandler.logError(e, context: 'BrandService.getCampaignsForStore - Google Sheets');
        debugPrint('Google Sheets hatası, hardcoded kampanyalar kullanılıyor: $e');
        // Fallback: hardcoded kampanyalar
      }
    }
    
    // Initialize demo campaigns if empty (Story 5.1)
    // Hardcoded demo campaigns (3-5 campaigns for MVP)
    if (_campaigns.isEmpty) {
      _campaigns = [
        // Teknosa campaigns
        Campaign(
          id: 'c1',
          brandId: '1',
          storeId: '1-1',
          title: 'Telefon ve Tablet İndirimi',
          description: 'Tüm telefon ve tabletlerde %20 indirim',
          discountPercentage: 20.0,
          discountCode: 'TEKNO20',
          startDate: DateTime.now().subtract(const Duration(days: 1)),
          endDate: DateTime.now().add(const Duration(days: 7)),
          isExclusive: true,
        ),
        // MediaMarkt campaigns
        Campaign(
          id: 'c2',
          brandId: '2',
          storeId: '2-1',
          title: 'Elektronik Ürünlerde İndirim',
          description: 'Seçili elektronik ürünlerde %25 indirim',
          discountPercentage: 25.0,
          discountCode: 'MEDIA25',
          startDate: DateTime.now().subtract(const Duration(days: 2)),
          endDate: DateTime.now().add(const Duration(days: 5)),
        ),
        // Migros campaigns
        Campaign(
          id: 'c3',
          brandId: '3',
          storeId: '3-1',
          title: 'Haftalık Ürünlerde İndirim',
          description: 'Seçili ürünlerde %15 indirim',
          discountPercentage: 15.0,
          startDate: DateTime.now().subtract(const Duration(days: 2)),
          endDate: DateTime.now().add(const Duration(days: 5)),
        ),
        // CarrefourSA campaigns
        Campaign(
          id: 'c4',
          brandId: '4',
          storeId: '4-1',
          title: 'Günlük İhtiyaçlar İndirimi',
          description: 'Günlük ihtiyaç ürünlerinde %10 indirim',
          discountPercentage: 10.0,
          discountCode: 'CARREF10',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 7)),
        ),
        // Zara campaigns
        Campaign(
          id: 'c5',
          brandId: '5',
          storeId: '5-1',
          title: 'Yaz Koleksiyonu',
          description: 'Yaz ürünlerinde %30 indirim',
          discountPercentage: 30.0,
          discountCode: 'ZARA30',
          startDate: DateTime.now(),
          endDate: DateTime.now().add(const Duration(days: 10)),
          isExclusive: true,
        ),
      ];
      
      // Save campaigns to cache (Story 5.6)
      // Campaign data cached locally (FR66)
      await _saveCampaignsCache();
    }

    // Return cached campaigns filtered by store and active status
    // Displays cached campaign data (FR67) - Story 5.6
    return _campaigns
        .where((campaign) =>
            campaign.storeId == storeId && campaign.isActive)
        .toList();
  }

  /// Get campaigns for specific brand (Story 5.1)
  /// 
  /// Returns active campaigns for brand
  /// Expired campaigns are automatically filtered out (FR31)
  /// Filters campaigns by brandId to ensure only selected brand campaigns are returned
  Future<List<Campaign>> getCampaignsForBrand(String brandId) async {
    // Initialize and load cache if needed (Story 5.6)
    await _initialize();
    
    // Google Sheets kullanılıyorsa kampanyaları oradan çek
    if (_googleSheetIdCampaigns != null && _campaigns.isEmpty) {
      try {
        debugPrint('Google Sheets\'ten kampanyalar yükleniyor...');
        
        final campaigns = await _sheetsService.fetchCampaigns(
          sheetId: _googleSheetIdCampaigns!,
          sheetName: 'campaigns',
        );
        
        // Cache'e kaydet
        _campaigns = campaigns;
        await _saveCampaignsCache();
        
        debugPrint('Google Sheets\'ten ${campaigns.length} kampanya yüklendi');
      } catch (e) {
        ErrorHandler.logError(e, context: 'BrandService.getCampaignsForBrand - Google Sheets');
        debugPrint('Google Sheets hatası, cache\'den veya hardcoded kampanyalar kullanılıyor: $e');
        // Fallback: cache'den veya hardcoded kampanyalar
        if (_campaigns.isEmpty) {
          await getCampaignsForStore('1-1'); // Initialize hardcoded campaigns
        }
      }
    } else if (_campaigns.isEmpty) {
      // Initialize campaigns if empty (hardcoded fallback)
      await getCampaignsForStore('1-1'); // Initialize campaigns
    }
    
    // Filter campaigns by brandId and active status
    // This ensures only campaigns for the specified brand are returned
    // Campaigns with storeId='*' are valid for all stores of this brand
    return _campaigns
        .where((campaign) => 
            campaign.brandId == brandId || 
            campaign.brandId.toString() == brandId.toString())
        .where((campaign) => campaign.isActive)
        .toList();
  }

  /// Get all active campaigns (Story 5.1)
  /// 
  /// Returns all active campaigns across all stores
  /// Expired campaigns are automatically filtered out (FR31)
  /// Campaign data cached in memory (FR66)
  /// Loads from cache if available (Story 5.6)
  Future<List<Campaign>> getAllActiveCampaigns() async {
    // Initialize and load cache if needed (Story 5.6)
    await _initialize();
    
    // Initialize campaigns if empty
    if (_campaigns.isEmpty) {
      await getCampaignsForStore('1-1'); // Initialize campaigns
    }
    
    // Return only active campaigns (FR31)
    // Campaign data cached in memory (FR66)
    // Displays cached campaign data (FR67) - Story 5.6
    return _campaigns.where((campaign) => campaign.isActive).toList();
  }

  /// Sync campaign data when online (Story 5.6)
  /// 
  /// When app comes back online:
  /// - App syncs campaign data (FR68)
  /// - Updates campaign list with latest data
  /// - Refreshes expired campaigns
  Future<void> syncCampaignData() async {
    // Initialize and load cache if needed
    await _initialize();
    
    // For MVP: Reload campaigns (in production, this would fetch from API)
    // This refreshes expired campaigns and updates cache
    _campaigns.clear();
    await getCampaignsForStore('1-1'); // Reinitialize to refresh
    
    // Save updated campaigns to cache (Story 5.6)
    await _saveCampaignsCache();
  }

  // Kullanıcının seçtiği markaları kaydet
  Future<void> saveSelectedBrands(List<String> brandIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('selected_brands', brandIds);
  }

  // Kullanıcının seçtiği markaları yükle
  Future<List<String>> getSelectedBrands() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList('selected_brands') ?? [];
  }

  Future<List<Brand>> getSelectedBrandsData() async {
    final selectedIds = await getSelectedBrands();
    final allBrands = await getAllBrands();
    return allBrands.where((brand) => selectedIds.contains(brand.id)).toList();
  }
}

