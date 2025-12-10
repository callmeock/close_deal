# Google Sheets Kullanım Örneği

## Hızlı Başlangıç

### 1. Google Sheets'i Hazırlayın

1. Google Sheets'te yeni bir dosya oluşturun
2. Üç sheet oluşturun: `brands`, `stores`, `campaigns`
3. CSV dosyalarındaki verileri kopyalayıp yapıştırın

### 2. Sheet'i Public Yapın

- **Paylaş** → **"Herkesi görüntüleyebilir"** → **Bağlantıyı kopyala**

### 3. Sheet ID'yi Bulun

URL'den Sheet ID'yi çıkarın:
```
https://docs.google.com/spreadsheets/d/1ABC123xyz456/edit
                                    ^^^^^^^^^^^^^^^^
                                    Bu kısım Sheet ID
```

### 4. BrandService'i Güncelleyin

`lib/services/brand_service.dart` dosyasını açın ve şu değişiklikleri yapın:

```dart
import 'google_sheets_service.dart';

class BrandService {
  // ... mevcut kod ...
  
  // Google Sheets ID'yi buraya ekleyin
  static const String? _googleSheetId = 'YOUR_SHEET_ID_HERE'; // null = hardcoded kullan
  
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  
  Future<List<Brand>> getAllBrands() async {
    await _initialize();
    
    // Google Sheets kullanılıyorsa
    if (_googleSheetId != null && _googleSheetId!.isNotEmpty) {
      try {
        final brands = await _sheetsService.fetchBrands(
          sheetId: _googleSheetId!,
          sheetName: 'brands',
        );
        
        // Mağazaları da çek ve markalara ekle
        final stores = await _sheetsService.fetchStores(
          sheetId: _googleSheetId!,
          sheetName: 'stores',
        );
        
        // Mağazaları markalara ekle
        for (final brand in brands) {
          final brandStores = stores.where((s) => s.brandId == brand.id).toList();
          // Brand modeli immutable olduğu için yeni liste oluşturmalıyız
          // Bu durumda Brand modelini güncellemek gerekebilir
        }
        
        // Cache'e kaydet
        _allBrands = brands;
        await _saveBrandsCache();
        
        return brands;
      } catch (e) {
        debugPrint('Google Sheets hatası, hardcoded veriler kullanılıyor: $e');
        // Fallback: hardcoded veriler
      }
    }
    
    // Hardcoded veriler (fallback veya varsayılan)
    return _allBrands;
  }
  
  Future<List<Campaign>> getCampaignsForStore(String storeId) async {
    await _initialize();
    
    // Google Sheets kullanılıyorsa
    if (_googleSheetId != null && _googleSheetId!.isNotEmpty) {
      try {
        final allCampaigns = await _sheetsService.fetchCampaigns(
          sheetId: _googleSheetId!,
          sheetName: 'campaigns',
        );
        
        // Cache'e kaydet
        _campaigns = allCampaigns;
        await _saveCampaignsCache();
        
        // Store'a göre filtrele
        return allCampaigns
            .where((c) => c.storeId == storeId && c.isActive)
            .toList();
      } catch (e) {
        debugPrint('Google Sheets hatası, hardcoded kampanyalar kullanılıyor: $e');
        // Fallback: hardcoded kampanyalar
      }
    }
    
    // Hardcoded kampanyalar (fallback)
    if (_campaigns.isEmpty) {
      await getCampaignsForStore('1-1'); // Initialize
    }
    
    return _campaigns
        .where((c) => c.storeId == storeId && c.isActive)
        .toList();
  }
}
```

## Test Etme

1. Sheet ID'yi `_googleSheetId` değişkenine ekleyin
2. Uygulamayı çalıştırın
3. Veriler Google Sheets'ten yüklenecektir
4. Sheet'te değişiklik yapın ve uygulamayı yenileyin

## Önemli Notlar

⚠️ **Brand Model Immutable**: Brand modeli immutable olduğu için mağazaları eklemek için modeli güncellemek gerekebilir. Alternatif olarak, mağazaları ayrı tutup brandId ile eşleştirebilirsiniz.

✅ **Cache Desteği**: Veriler otomatik olarak cache'lenir, offline modda da çalışır.

✅ **Error Handling**: Hata durumunda otomatik olarak hardcoded verilere geçer.

