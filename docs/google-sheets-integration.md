# Google Sheets Entegrasyonu

Close Deal uygulaması Google Sheets'ten veri çekebilir. Bu sayede verilerinizi Google Sheets'te yönetip, uygulamanın bu verileri kullanmasını sağlayabilirsiniz.

## Kurulum

### 1. Google Sheets'i Hazırlama

1. Google Sheets'te yeni bir dosya oluşturun
2. Üç ayrı sheet (tab) oluşturun:
   - `brands` - Markalar
   - `stores` - Mağazalar  
   - `campaigns` - Kampanyalar

### 2. Sheet Formatı

#### brands Sheet
| id | name | logoUrl | category |
|----|------|---------|----------|
| 1 | Teknosa | | Elektronik |
| 2 | MediaMarkt | | Elektronik |

#### stores Sheet
| id | brandId | name | latitude | longitude | address | radius |
|----|---------|------|----------|-----------|---------|--------|
| 1-1 | 1 | Teknosa Kadıköy | 40.9900 | 29.0200 | Kadıköy İstanbul | 100.0 |

#### campaigns Sheet
| id | brandId | storeId | title | description | discountPercentage | discountCode | startDate | endDate | imageUrl | isExclusive |
|----|---------|---------|-------|-------------|-------------------|--------------|-----------|---------|----------|-------------|
| c1 | 1 | 1-1 | Telefon İndirimi | %20 indirim | 20.0 | TEKNO20 | 2025-11-30T00:00:00Z | 2025-12-08T00:00:00Z | | true |

**Önemli Notlar:**
- İlk satır header (başlık) olmalıdır
- Tarihler ISO 8601 formatında olmalıdır: `YYYY-MM-DDTHH:mm:ssZ`
- `isExclusive` için `true`/`false` veya `1`/`0` kullanabilirsiniz
- Boş hücreler için `null` değer kabul edilir

### 3. Google Sheets'i Public Yapma

1. Google Sheets'te **"Paylaş"** butonuna tıklayın
2. **"Herkesi görüntüleyebilir"** seçeneğini seçin
3. **"Bağlantıyı kopyala"** ile linki alın

### 4. Sheet ID'yi Bulma

Google Sheets URL'sinden Sheet ID'yi çıkarın:

```
https://docs.google.com/spreadsheets/d/{SHEET_ID}/edit#gid=0
```

Örnek:
- URL: `https://docs.google.com/spreadsheets/d/1ABC123xyz/edit`
- Sheet ID: `1ABC123xyz`

## Kullanım

### BrandService'i Güncelleme

`BrandService`'i Google Sheets'ten veri çekecek şekilde güncelleyin:

```dart
import 'package:close_deal/services/google_sheets_service.dart';

class BrandService {
  final GoogleSheetsService _sheetsService = GoogleSheetsService();
  
  // Google Sheets ID'yi buraya ekleyin
  static const String _googleSheetId = 'YOUR_SHEET_ID_HERE';
  
  Future<List<Brand>> getAllBrands() async {
    try {
      // Google Sheets'ten markaları çek
      final brands = await _sheetsService.fetchBrands(
        sheetId: _googleSheetId,
        sheetName: 'brands',
      );
      
      // Mağazaları da çek ve markalara ekle
      final stores = await _sheetsService.fetchStores(
        sheetId: _googleSheetId,
        sheetName: 'stores',
      );
      
      // Mağazaları markalara ekle
      for (final brand in brands) {
        brand.stores.addAll(
          stores.where((store) => store.brandId == brand.id)
        );
      }
      
      return brands;
    } catch (e) {
      // Hata durumunda fallback olarak hardcoded verileri kullan
      debugPrint('Google Sheets hatası: $e');
      return _getHardcodedBrands();
    }
  }
  
  Future<List<Campaign>> getCampaignsForStore(String storeId) async {
    try {
      final campaigns = await _sheetsService.fetchCampaigns(
        sheetId: _googleSheetId,
        sheetName: 'campaigns',
      );
      
      return campaigns
          .where((c) => c.storeId == storeId && c.isActive)
          .toList();
    } catch (e) {
      debugPrint('Google Sheets hatası: $e');
      return _getHardcodedCampaigns();
    }
  }
}
```

### AppPreferences ile Sheet ID Saklama

Sheet ID'yi kullanıcı ayarlarında saklayabilirsiniz:

```dart
// AppPreferences'a ekleyin
Future<void> setGoogleSheetId(String sheetId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('google_sheet_id', sheetId);
}

Future<String?> getGoogleSheetId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('google_sheet_id');
}
```

## Avantajlar

✅ **Kolay Veri Yönetimi**: Google Sheets'te verileri kolayca düzenleyebilirsiniz  
✅ **Gerçek Zamanlı Güncelleme**: Sheet'i güncellediğinizde uygulama yeni verileri çeker  
✅ **Offline Desteği**: Veriler cache'lenir, offline modda da çalışır  
✅ **Çoklu Kullanıcı**: Ekip üyeleri aynı sheet'i düzenleyebilir  
✅ **Ücretsiz**: Google Sheets ücretsizdir  

## Sınırlamalar

⚠️ **Public Sheet Gerekli**: Sheet'in public olması gerekir (herkes görüntüleyebilir)  
⚠️ **Rate Limiting**: Google Sheets API'nin rate limit'i vardır (çok fazla istek yapmayın)  
⚠️ **Format Kontrolü**: Veri formatı doğru olmalıdır (tarih formatı, veri tipleri)  
⚠️ **Güvenlik**: Public sheet olduğu için hassas veriler saklamayın  

## Güvenlik Önerileri

1. **Sadece Public Veriler**: Sadece herkese açık olması gereken verileri saklayın
2. **API Key Kullanımı**: Production için Google Sheets API v4 kullanmayı düşünün (authentication gerektirir)
3. **Veri Doğrulama**: Gelen verileri mutlaka validate edin
4. **Error Handling**: Hata durumlarında fallback mekanizması kullanın

## Alternatif: Google Sheets API v4

Daha güvenli bir yöntem için Google Sheets API v4 kullanabilirsiniz:

1. Google Cloud Console'da proje oluşturun
2. Google Sheets API'yi etkinleştirin
3. Service Account oluşturun
4. API key ile authenticated istekler yapın

Bu yöntem için `googleapis` paketi gerekir:
```yaml
dependencies:
  googleapis: ^13.0.0
```

## Sorun Giderme

### "Failed to load" Hatası
- Sheet ID'nin doğru olduğundan emin olun
- Sheet'in public olduğunu kontrol edin
- İnternet bağlantınızı kontrol edin

### "Invalid format" Hatası
- Header satırının doğru olduğundan emin olun
- Tarih formatının ISO 8601 olduğunu kontrol edin
- Boş hücrelerin doğru şekilde işlendiğini kontrol edin

### Veriler Görünmüyor
- Sheet name'lerin doğru olduğundan emin olun (case-sensitive)
- Verilerin doğru kolonlarda olduğunu kontrol edin
- Cache'i temizleyip tekrar deneyin

