# Google Sheets Kurulum Rehberi

## Sheet ID'leriniz

BrandService'e aşağıdaki Sheet ID'ler eklenmiştir:

- **Brands Sheet**: `12nKtr0agz4byZ7Rdk1PbK6wciRRAAynyhhpEvZ6OTwA`
- **Stores Sheet**: `1yNka23ezp8EXe32dmTeF_WZkc-NMs3x-dbgU4xVlHeM`
- **Campaigns Sheet**: `1H0ppD42YruEPY_tp0MmmR-PpYYzo-oVvwCLsAu4O84s`

## Önemli: Sheet'leri Public Yapın

Her bir Google Sheet'i **public** yapmanız gerekiyor:

1. Her sheet'i açın
2. **"Paylaş"** butonuna tıklayın
3. **"Herkesi görüntüleyebilir"** seçeneğini seçin
4. **"Bitti"** butonuna tıklayın

⚠️ **Sheet public değilse uygulama verileri çekemez!**

## Sheet Formatı Kontrolü

### Brands Sheet Formatı
İlk satır header olmalı:
```
id | name | logoUrl | category
```

Örnek veri:
```
1 | Teknosa | | Elektronik
2 | MediaMarkt | | Elektronik
```

### Stores Sheet Formatı
İlk satır header olmalı:
```
id | brandId | name | latitude | longitude | address | radius
```

Örnek veri:
```
1-1 | 1 | Teknosa Kadıköy | 40.9900 | 29.0200 | Kadıköy İstanbul | 100.0
```

### Campaigns Sheet Formatı
İlk satır header olmalı:
```
id | brandId | storeId | title | description | discountPercentage | discountCode | startDate | endDate | imageUrl | isExclusive
```

Örnek veri:
```
c1 | 1 | 1-1 | Telefon İndirimi | %20 indirim | 20.0 | TEKNO20 | 2025-11-30T00:00:00Z | 2025-12-08T00:00:00Z | | true
```

## Tarih Formatı

Kampanya tarihleri **ISO 8601** formatında olmalıdır:
- Format: `YYYY-MM-DDTHH:mm:ssZ`
- Örnek: `2025-12-01T00:00:00Z`

## Test Etme

1. Sheet'lerin public olduğundan emin olun
2. Uygulamayı çalıştırın
3. Debug console'da şu mesajları görmelisiniz:
   - `Google Sheets'ten markalar yükleniyor...`
   - `Google Sheets'ten X marka yüklendi`
   - `Google Sheets'ten kampanyalar yükleniyor...`
   - `Google Sheets'ten X kampanya yüklendi`

## Sorun Giderme

### "Failed to load" Hatası
- Sheet'lerin public olduğundan emin olun
- Sheet ID'lerin doğru olduğunu kontrol edin
- İnternet bağlantınızı kontrol edin

### Veriler Görünmüyor
- Sheet formatının doğru olduğunu kontrol edin
- Header satırının ilk satırda olduğundan emin olun
- Boş satırların olmadığından emin olun

### Tarih Formatı Hatası
- Tarihlerin ISO 8601 formatında olduğundan emin olun
- Örnek: `2025-12-01T00:00:00Z`

## Fallback Mekanizması

Eğer Google Sheets'ten veri çekilemezse:
- Önce cache'den yüklenmeye çalışılır
- Cache de yoksa hardcoded demo veriler kullanılır
- Uygulama çalışmaya devam eder

## Sheet Name (Tab Name)

Her sheet dosyasında tek bir tab varsa, sheet name parametresi otomatik olarak ilk tab'ı kullanır. Eğer birden fazla tab varsa, tab adını belirtmeniz gerekebilir.

BrandService'te şu anda:
- Brands: `sheetName: 'brands'`
- Stores: `sheetName: 'stores'`
- Campaigns: `sheetName: 'campaigns'`

Eğer tab adlarınız farklıysa, `lib/services/brand_service.dart` dosyasında `sheetName` parametrelerini güncelleyin.

