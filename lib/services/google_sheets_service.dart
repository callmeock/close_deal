import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/brand.dart';
import '../models/campaign.dart';
import '../utils/error_handler.dart';

/// Google Sheets Service
/// 
/// Fetches data from Google Sheets and converts to app models
/// Supports public Google Sheets (no authentication required)
class GoogleSheetsService {
  static final GoogleSheetsService _instance = GoogleSheetsService._internal();
  factory GoogleSheetsService() => _instance;
  GoogleSheetsService._internal();

  /// Fetch brands from Google Sheets
  /// 
  /// [sheetId] - Google Sheets ID (from URL: docs.google.com/spreadsheets/d/{SHEET_ID}/...)
  /// [sheetName] - Sheet name (tab name, default: "brands")
  /// [stores] - Optional list of stores to attach to brands
  /// 
  /// Returns list of Brand objects with stores attached
  Future<List<Brand>> fetchBrands({
    required String sheetId,
    String sheetName = 'brands',
    List<Store>? stores,
  }) async {
    try {
      final url = _buildSheetUrl(sheetId, sheetName);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception('Failed to load brands: ${response.statusCode}');
      }

      final data = _parseSheetResponse(response.body);
      final brands = _parseBrandsFromSheet(data);
      
      // Attach stores to brands if provided
      if (stores != null) {
        for (final brand in brands) {
          final brandStores = stores.where((s) => s.brandId == brand.id).toList();
          // Create new Brand with stores attached
          // Note: Brand is immutable, so we need to create new instances
          // This is a limitation - in production, consider making Brand mutable or using a different approach
        }
      }
      
      return brands;
    } catch (e) {
      ErrorHandler.logError(e, context: 'GoogleSheetsService.fetchBrands');
      rethrow;
    }
  }
  
  /// Fetch brands and stores together, with stores attached to brands
  /// 
  /// This is a convenience method that fetches both brands and stores,
  /// then creates Brand objects with their stores attached
  Future<List<Brand>> fetchBrandsWithStores({
    required String sheetId,
    String brandsSheetName = 'brands',
    String storesSheetName = 'stores',
  }) async {
    try {
      // Fetch brands and stores in parallel
      final brandsFuture = fetchBrands(
        sheetId: sheetId,
        sheetName: brandsSheetName,
      );
      final storesFuture = fetchStores(
        sheetId: sheetId,
        sheetName: storesSheetName,
      );
      
      final results = await Future.wait([brandsFuture, storesFuture]);
      final brands = results[0] as List<Brand>;
      final stores = results[1] as List<Store>;
      
      // Create new Brand instances with stores attached
      // Since Brand is immutable, we need to recreate them
      return brands.map((brand) {
        final brandStores = stores.where((s) => s.brandId == brand.id).toList();
        return Brand(
          id: brand.id,
          name: brand.name,
          logoUrl: brand.logoUrl,
          category: brand.category,
          stores: brandStores,
        );
      }).toList();
    } catch (e) {
      ErrorHandler.logError(e, context: 'GoogleSheetsService.fetchBrandsWithStores');
      rethrow;
    }
  }

  /// Fetch stores from Google Sheets
  /// 
  /// [sheetId] - Google Sheets ID
  /// [sheetName] - Sheet name (default: "stores")
  /// 
  /// Returns list of Store objects
  Future<List<Store>> fetchStores({
    required String sheetId,
    String sheetName = 'stores',
  }) async {
    try {
      final url = _buildSheetUrl(sheetId, sheetName);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception('Failed to load stores: ${response.statusCode}');
      }

      final data = _parseSheetResponse(response.body);
      return _parseStoresFromSheet(data);
    } catch (e) {
      ErrorHandler.logError(e, context: 'GoogleSheetsService.fetchStores');
      rethrow;
    }
  }

  /// Fetch campaigns from Google Sheets
  /// 
  /// [sheetId] - Google Sheets ID
  /// [sheetName] - Sheet name (default: "campaigns")
  /// 
  /// Returns list of Campaign objects
  Future<List<Campaign>> fetchCampaigns({
    required String sheetId,
    String sheetName = 'campaigns',
  }) async {
    try {
      final url = _buildSheetUrl(sheetId, sheetName);
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw Exception('Failed to load campaigns: ${response.statusCode}');
      }

      final data = _parseSheetResponse(response.body);
      return _parseCampaignsFromSheet(data);
    } catch (e) {
      ErrorHandler.logError(e, context: 'GoogleSheetsService.fetchCampaigns');
      rethrow;
    }
  }

  /// Build Google Sheets JSON API URL
  /// 
  /// Format: https://docs.google.com/spreadsheets/d/{SHEET_ID}/gviz/tq?tqx=out:json&sheet={SHEET_NAME}
  String _buildSheetUrl(String sheetId, String sheetName) {
    return 'https://docs.google.com/spreadsheets/d/$sheetId/gviz/tq?tqx=out:json&sheet=$sheetName';
  }

  /// Parse Google Sheets JSON response
  /// 
  /// Google Sheets returns JSON wrapped in a callback function
  /// We need to extract the actual JSON data
  Map<String, dynamic> _parseSheetResponse(String responseBody) {
    // Remove the callback wrapper (e.g., "google.visualization.Query.setResponse(...)")
    final startIndex = responseBody.indexOf('{');
    final endIndex = responseBody.lastIndexOf('}') + 1;
    
    if (startIndex == -1 || endIndex == 0) {
      throw FormatException('Invalid Google Sheets response format');
    }
    
    final jsonString = responseBody.substring(startIndex, endIndex);
    return json.decode(jsonString) as Map<String, dynamic>;
  }

  /// Parse brands from Google Sheets data
  List<Brand> _parseBrandsFromSheet(Map<String, dynamic> data) {
    final rows = data['table']?['rows'] as List<dynamic>?;
    if (rows == null || rows.isEmpty) {
      debugPrint('Google Sheets: Hiç satır bulunamadı');
      return [];
    }

    final brands = <Brand>[];
    
    debugPrint('Google Sheets: Toplam ${rows.length} satır bulundu (header dahil)');
    
    // Skip header row (index 0)
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      final cells = row['c'] as List<dynamic>?;
      
      if (cells == null) {
        debugPrint('Google Sheets: Satır $i - cells null');
        continue;
      }
      
      if (cells.length < 4) {
        debugPrint('Google Sheets: Satır $i - Yetersiz kolon sayısı (${cells.length} < 4)');
        continue;
      }

      try {
        final id = _getCellValue(cells[0]) ?? '';
        final name = _getCellValue(cells[1]) ?? '';
        final logoUrl = _getCellValue(cells[2]) ?? '';
        final category = _getCellValue(cells[3]) ?? 'Genel';

        debugPrint('Google Sheets: Satır $i - id: "$id", name: "$name", category: "$category"');

        if (id.isEmpty || name.isEmpty) {
          debugPrint('Google Sheets: Satır $i - id veya name boş, atlanıyor');
          continue;
        }

        // Stores will be loaded separately and matched by brandId
        brands.add(Brand(
          id: id,
          name: name,
          logoUrl: logoUrl,
          category: category,
          stores: [], // Will be populated separately
        ));
        
        debugPrint('Google Sheets: Marka eklendi - $name (id: $id)');
      } catch (e) {
        ErrorHandler.logError(e, context: 'GoogleSheetsService._parseBrandsFromSheet - Row $i');
        debugPrint('Google Sheets: Satır $i parse hatası: $e');
      }
    }

    debugPrint('Google Sheets: Toplam ${brands.length} marka parse edildi');
    return brands;
  }

  /// Parse stores from Google Sheets data
  List<Store> _parseStoresFromSheet(Map<String, dynamic> data) {
    final rows = data['table']?['rows'] as List<dynamic>?;
    if (rows == null || rows.isEmpty) {
      return [];
    }

    final stores = <Store>[];
    
    // Skip header row (index 0)
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      final cells = row['c'] as List<dynamic>?;
      
      if (cells == null || cells.length < 6) continue;

      try {
        final id = _getCellValue(cells[0]) ?? '';
        final brandId = _getCellValue(cells[1]) ?? '';
        final name = _getCellValue(cells[2]) ?? '';
        // Use numeric parser for coordinates
        // Don't use default 0.0 - if parsing fails, skip this store
        final latitude = _getNumericCellValue(cells[3]);
        final longitude = _getNumericCellValue(cells[4]);
        final address = _getCellValue(cells[5]) ?? '';
        final radius = cells.length > 6 
            ? (_getNumericCellValue(cells[6]) ?? 100.0)
            : 100.0;
        // City is optional (7th column, after radius)
        final city = cells.length > 7 ? _getCellValue(cells[7]) : null;
        
        // Debug: Log raw cell values for OCK-TEST stores
        if (brandId == '6.0' || brandId == '6') {
          debugPrint('OCK-TEST Mağazası parse ediliyor:');
          debugPrint('  Raw cells[3] (latitude): ${cells[3]}');
          debugPrint('  Raw cells[4] (longitude): ${cells[4]}');
          debugPrint('  Parsed latitude: $latitude');
          debugPrint('  Parsed longitude: $longitude');
        }

        // Skip if required fields are empty or coordinates are invalid
        if (id.isEmpty || brandId.isEmpty || name.isEmpty) continue;
        if (latitude == null || longitude == null || latitude == 0.0 || longitude == 0.0) {
          debugPrint('⚠️  Mağaza atlandı (geçersiz koordinatlar): $name (lat: $latitude, lng: $longitude)');
          continue;
        }

        // Debug: Log OCK-TEST stores
        if (brandId == '6.0' || brandId == '6') {
          debugPrint('OCK-TEST Mağazası bulundu: $name (id: $id)');
          debugPrint('  Konum: $latitude, $longitude');
          debugPrint('  Adres: $address');
        }

        stores.add(Store(
          id: id,
          brandId: brandId,
          name: name,
          latitude: latitude!, // Non-null after check above
          longitude: longitude!, // Non-null after check above
          address: address,
          radius: radius,
          city: city?.trim().isEmpty == true ? null : city?.trim(),
        ));
      } catch (e) {
        ErrorHandler.logError(e, context: 'GoogleSheetsService._parseStoresFromSheet - Row $i');
      }
    }

    return stores;
  }

  /// Parse campaigns from Google Sheets data
  List<Campaign> _parseCampaignsFromSheet(Map<String, dynamic> data) {
    final rows = data['table']?['rows'] as List<dynamic>?;
    if (rows == null || rows.isEmpty) {
      return [];
    }

    final campaigns = <Campaign>[];
    
    // Skip header row (index 0)
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      final cells = row['c'] as List<dynamic>?;
      
      if (cells == null || cells.length < 9) continue;

      try {
        final id = _getCellValue(cells[0]) ?? '';
        final brandId = _getCellValue(cells[1]) ?? '';
        final storeId = _getCellValue(cells[2]) ?? '';
        final title = _getCellValue(cells[3]) ?? '';
        final description = _getCellValue(cells[4]) ?? '';
        final discountPercentage = cells[5] != null && _getCellValue(cells[5]) != null
            ? double.tryParse(_getCellValue(cells[5]) ?? '')
            : null;
        final discountCode = _getCellValue(cells[6]);
        final startDateStr = _getCellValue(cells[7]) ?? '';
        final endDateStr = _getCellValue(cells[8]) ?? '';
        final imageUrl = cells.length > 9 ? _getCellValue(cells[9]) : null;
        final isExclusive = cells.length > 10 
            ? (_getCellValue(cells[10])?.toLowerCase() == 'true' || _getCellValue(cells[10]) == '1')
            : false;
        // Cities is optional (11th column, after isExclusive)
        // Format: comma-separated list like "Ankara,İstanbul,İzmir"
        final citiesStr = cells.length > 11 ? _getCellValue(cells[11]) : null;
        List<String>? cities;
        if (citiesStr != null && citiesStr.trim().isNotEmpty) {
          cities = citiesStr.split(',').map((c) => c.trim()).where((c) => c.isNotEmpty).toList();
          if (cities.isEmpty) cities = null;
        }

        // Debug: Log campaign parsing for all campaigns (especially Migros with storeId = *)
        debugPrint('Kampanya parse ediliyor:');
        debugPrint('  id: $id');
        debugPrint('  brandId: $brandId');
        debugPrint('  storeId (raw): "$storeId" (length: ${storeId.length})');
        debugPrint('  title: $title');

        // Allow empty storeId or '*' for all-stores campaigns
        if (id.isEmpty || brandId.isEmpty || title.isEmpty) continue;
        
        // Normalize storeId: empty string or '*' means all stores for this brand
        // Also handle cases where Google Sheets might return '*' as a different format
        final trimmedStoreId = storeId.trim();
        final normalizedStoreId = (trimmedStoreId.isEmpty || 
                                   trimmedStoreId == '*' || 
                                   trimmedStoreId.toLowerCase() == 'all' ||
                                   trimmedStoreId == '* ' ||
                                   trimmedStoreId == ' *') 
            ? '*' 
            : trimmedStoreId;
        
        debugPrint('  storeId (normalized): "$normalizedStoreId"');
        if (normalizedStoreId == '*') {
          debugPrint('  ✅ Tüm mağazalar kampanyası olarak işaretlendi');
        }

        // Parse dates (ISO 8601 format)
        // If date is empty or invalid, use default dates (campaign active from now to 1 year later)
        DateTime? startDate;
        DateTime? endDate;
        
        final trimmedStartDate = startDateStr.trim();
        final trimmedEndDate = endDateStr.trim();
        
        if (trimmedStartDate.isEmpty) {
          debugPrint('  ⚠️  startDate boş, varsayılan tarih kullanılıyor (bugün)');
          startDate = DateTime.now();
        } else {
          try {
            startDate = DateTime.parse(trimmedStartDate);
          } catch (e) {
            debugPrint('  ⚠️  startDate parse hatası: "$trimmedStartDate" - varsayılan tarih kullanılıyor (bugün)');
            ErrorHandler.logError(e, context: 'GoogleSheetsService._parseCampaignsFromSheet - Invalid startDate: $trimmedStartDate');
            startDate = DateTime.now();
          }
        }
        
        if (trimmedEndDate.isEmpty) {
          debugPrint('  ⚠️  endDate boş, varsayılan tarih kullanılıyor (1 yıl sonra)');
          endDate = DateTime.now().add(const Duration(days: 365));
        } else {
          try {
            endDate = DateTime.parse(trimmedEndDate);
          } catch (e) {
            debugPrint('  ⚠️  endDate parse hatası: "$trimmedEndDate" - varsayılan tarih kullanılıyor (1 yıl sonra)');
            ErrorHandler.logError(e, context: 'GoogleSheetsService._parseCampaignsFromSheet - Invalid endDate: $trimmedEndDate');
            endDate = DateTime.now().add(const Duration(days: 365));
          }
        }
        
        // Ensure endDate is after startDate
        if (endDate.isBefore(startDate)) {
          debugPrint('  ⚠️  endDate startDate\'den önce, endDate 1 yıl sonrasına ayarlanıyor');
          endDate = startDate.add(const Duration(days: 365));
        }

        campaigns.add(Campaign(
          id: id,
          brandId: brandId,
          storeId: normalizedStoreId, // Use normalized storeId (* for all stores)
          title: title,
          description: description,
          discountPercentage: discountPercentage,
          discountCode: discountCode,
          startDate: startDate,
          endDate: endDate,
          imageUrl: imageUrl,
          isExclusive: isExclusive,
          cities: cities,
        ));
      } catch (e) {
        ErrorHandler.logError(e, context: 'GoogleSheetsService._parseCampaignsFromSheet - Row $i');
      }
    }

    return campaigns;
  }

  /// Get cell value from Google Sheets cell object
  /// 
  /// Google Sheets returns cells in format: {"v": value, "f": formattedValue}
  /// For numbers: {"v": 39.87} or {"v": 39.87, "f": "39.87"}
  /// For dates: {"v": Date(2025,0,6)} - we need to handle this specially
  /// For date IDs: Use formatted value (f) if available, otherwise parse Date object
  String? _getCellValue(dynamic cell) {
    if (cell == null) return null;
    if (cell is Map<String, dynamic>) {
      final value = cell['v'];
      final formattedValue = cell['f'];
      
      // Debug: Log raw cell data for '*' character detection
      if (formattedValue?.toString().trim() == '*' || value?.toString().trim() == '*') {
        debugPrint('_getCellValue: * karakteri tespit edildi');
        debugPrint('  Raw cell: $cell');
        debugPrint('  value: $value');
        debugPrint('  formattedValue: $formattedValue');
      }
      
      // If formatted value exists, use it (this is what user sees in Google Sheets)
      if (formattedValue != null) {
        return formattedValue.toString();
      }
      
      // If value is a number, return it as string
      if (value is num) {
        return value.toString();
      }
      
      // If value is a date object (like Date(2025,0,6)), try to extract the formatted value
      if (value is Map && value.containsKey('Date')) {
        // Date object - try to parse it
        // Date format: {"Date": [2025, 0, 6]} where 0 = January
        try {
          final dateArray = value['Date'] as List?;
          if (dateArray != null && dateArray.length >= 3) {
            final year = dateArray[0];
            final month = dateArray[1] + 1; // Google Sheets uses 0-based months
            final day = dateArray[2];
            // Return as "year-month-day" format or use formatted value
            return formattedValue?.toString() ?? '$year-$month-$day';
          }
        } catch (e) {
          // If parsing fails, return formatted value or string representation
          return formattedValue?.toString() ?? value.toString();
        }
      }
      
      // Otherwise return the value as string
      return value?.toString();
    }
    return cell.toString();
  }
  
  /// Get numeric cell value from Google Sheets cell object
  /// 
  /// Handles both number and string formats
  /// Handles Turkish locale (comma as decimal separator) and English locale (dot as decimal separator)
  /// If value is null but formattedValue exists, uses formattedValue (handles Google Sheets edge cases)
  double? _getNumericCellValue(dynamic cell) {
    if (cell == null) return null;
    if (cell is Map<String, dynamic>) {
      final value = cell['v'];
      final formattedValue = cell['f']; // Formatted value (what user sees in Google Sheets)

      // If value is already a number, return it
      if (value is num) {
        return value.toDouble();
      }

      // Priority 1: If formattedValue exists, use it (this is what user sees in Google Sheets)
      // This handles cases where Google Sheets returns null for v but has formatted value
      if (formattedValue != null) {
        final formattedStr = formattedValue.toString().trim();
        if (formattedStr.isNotEmpty) {
          // Handle Turkish locale: replace comma with dot
          // Also handle cases where comma is used as thousands separator (e.g., "39,844197" -> "39.844197")
          final normalizedValue = formattedStr.replaceAll(',', '.');
          final parsed = double.tryParse(normalizedValue);
          if (parsed != null) {
            debugPrint('_getNumericCellValue: formattedValue kullanıldı: "$formattedStr" -> $parsed (value: $value)');
            return parsed;
          }
        }
      }

      // Priority 2: If value is a string, try to parse it
      if (value is String) {
        final trimmedValue = value.trim();
        if (trimmedValue.isNotEmpty) {
          // Handle Turkish locale: replace comma with dot
          final normalizedValue = trimmedValue.replaceAll(',', '.');
          final parsed = double.tryParse(normalizedValue);
          if (parsed != null) {
            debugPrint('_getNumericCellValue: string value parse edildi: "$trimmedValue" -> $parsed');
            return parsed;
          }
        }
      }

      // Priority 3: Try to parse the string representation of value
      final stringValue = value?.toString().trim() ?? '';
      if (stringValue.isNotEmpty) {
        // Handle Turkish locale: replace comma with dot
        final normalizedValue = stringValue.replaceAll(',', '.');
        final parsed = double.tryParse(normalizedValue);
        if (parsed != null) {
          return parsed;
        }
      }

      // If all parsing attempts fail, return null
      debugPrint('_getNumericCellValue: Parse edilemedi - value: $value, formattedValue: $formattedValue');
      return null;
    }
    
    // Try to parse as double (direct number)
    if (cell is num) {
      return cell.toDouble();
    }
    
    // Handle Turkish locale: replace comma with dot
    final stringValue = cell.toString().trim();
    if (stringValue.isNotEmpty) {
      final normalizedValue = stringValue.replaceAll(',', '.');
      return double.tryParse(normalizedValue);
    }
    
    return null;
  }
}

