# Veri Depolama ve Veritabanı Yapısı

## Genel Bakış

Close Deal uygulaması MVP aşamasında **yerel depolama** kullanmaktadır. Veriler **SharedPreferences** ve **in-memory cache** ile tutulmaktadır.

## Veri Depolama Yapısı

### 1. SharedPreferences (Yerel Depolama)

**Kullanım Alanları:**
- Kullanıcı tercihleri
- Seçili markalar
- Onboarding durumu
- Kullanıcı profil bilgileri
- Kampanya cache'i

**SharedPreferences Key'leri:**

| Key | Tip | Açıklama |
|-----|-----|----------|
| `selected_brands` | `List<String>` | Kullanıcının seçtiği marka ID'leri |
| `onboarding_completed` | `bool` | Onboarding tamamlandı mı? |
| `language` | `String` | Kullanıcının seçtiği dil (tr/en) |
| `user_name` | `String` | Kullanıcı adı |
| `user_email` | `String` | Kullanıcı e-posta adresi |
| `cached_brands` | `String` | Marka verilerinin JSON cache'i |
| `cached_campaigns` | `String` | Kampanya verilerinin JSON cache'i |
| `cache_timestamp` | `String` | Cache'in oluşturulma zamanı |
| `store_visit_timestamps` | `String` | Mağaza ziyaret zamanları (cooldown için) |

**Dosya Konumu:**
- Android: `/data/data/com.example.close_deal/shared_prefs/`
- iOS: `UserDefaults` (SharedPreferences wrapper)

### 2. In-Memory Cache

**BrandService Cache:**
- `_allBrands`: Tüm markaların listesi (List<Brand>)
- `_campaigns`: Tüm kampanyaların listesi (List<Campaign>)

**LocationService Cache:**
- `_currentPosition`: Kullanıcının mevcut konumu (Position?)
- `_monitoredStores`: İzlenen mağazaların listesi

**Özellikler:**
- Uygulama kapatıldığında temizlenir
- SharedPreferences'a kaydedilerek kalıcı hale getirilebilir
- Hızlı erişim için RAM'de tutulur

## Veri Modelleri

### Brand (Marka)

```dart
class Brand {
  final String id;           // Marka ID (örn: "1", "2")
  final String name;         // Marka adı (örn: "Teknosa")
  final String logoUrl;      // Logo URL'i
  final String category;     // Kategori (örn: "Elektronik")
  final List<Store> stores;  // Markaya ait mağazalar
}
```

**Tutulan Bilgiler:**
- Marka kimliği ve adı
- Logo görseli URL'i
- Kategori bilgisi
- Markaya ait mağazaların listesi

### Store (Mağaza)

```dart
class Store {
  final String id;         // Mağaza ID (örn: "1-1")
  final String brandId;    // Marka ID
  final String name;       // Mağaza adı
  final double latitude;   // Enlem
  final double longitude;  // Boylam
  final String address;    // Adres bilgisi
}
```

**Tutulan Bilgiler:**
- Mağaza kimliği ve adı
- Konum bilgileri (lat/lng)
- Adres bilgisi
- Hangi markaya ait olduğu

### Campaign (Kampanya)

```dart
class Campaign {
  final String id;                // Kampanya ID
  final String brandId;           // Marka ID
  final String storeId;           // Mağaza ID
  final String title;             // Kampanya başlığı
  final String description;       // Açıklama
  final double? discountPercentage; // İndirim yüzdesi
  final String? discountCode;     // İndirim kodu
  final DateTime startDate;       // Başlangıç tarihi
  final DateTime endDate;         // Bitiş tarihi
  final String? imageUrl;         // Kampanya görseli
  final bool isExclusive;         // Özel kampanya mı?
  
  bool get isActive => DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);
}
```

**Tutulan Bilgiler:**
- Kampanya kimliği ve detayları
- Hangi marka ve mağazaya ait olduğu
- İndirim bilgileri (yüzde, kod)
- Tarih aralığı (başlangıç/bitiş)
- Kampanya görseli
- Özel kampanya durumu

## Veri Akışı

### Marka Verileri

1. **İlk Yükleme:** Hardcoded demo veriler (`BrandService._allBrands`)
2. **Cache:** SharedPreferences'a JSON olarak kaydedilir
3. **Yeniden Yükleme:** Cache'den okunur, yoksa hardcoded veriler kullanılır

### Kampanya Verileri

1. **İlk Yükleme:** Hardcoded demo kampanyalar (`BrandService._campaigns`)
2. **Cache:** SharedPreferences'a JSON olarak kaydedilir
3. **Filtreleme:** 
   - Seçili markalara göre filtrelenir
   - Aktif kampanyalar (tarih kontrolü) filtrelenir
4. **Yenileme:** Uygulama açıldığında veya online olduğunda cache güncellenir

### Kullanıcı Seçimleri

1. **Marka Seçimi:** `selected_brands` key'ine kaydedilir
2. **Favoriler:** FavoritesProvider tarafından yönetilir
3. **Profil:** `user_name` ve `user_email` key'lerine kaydedilir

## Gelecek API Entegrasyonu

**Planlanan Yapı:**
- REST API endpoint'leri
- Firebase Firestore (opsiyonel)
- Backend servis entegrasyonu

**API Endpoint'leri (Planlanan):**
- `GET /api/brands` - Tüm markaları getir
- `GET /api/brands/{id}/campaigns` - Marka kampanyalarını getir
- `GET /api/stores/{id}/campaigns` - Mağaza kampanyalarını getir
- `POST /api/users/preferences` - Kullanıcı tercihlerini kaydet

## Veri Güvenliği

**Mevcut Durum:**
- SharedPreferences yerel cihazda şifrelenmemiş olarak saklanır
- Hassas bilgiler (şifreler) tutulmaz
- Firebase Auth session token'ları Firebase tarafından yönetilir

**Gelecek İyileştirmeler:**
- Şifreleme (flutter_secure_storage)
- Biometric authentication
- Token refresh mekanizması

## Cache Stratejisi

**Cache Süresi:**
- Markalar: Uygulama açılışında bir kez yüklenir
- Kampanyalar: Her 5 dakikada bir kontrol edilir
- Expired kampanyalar otomatik filtrelenir

**Offline Desteği:**
- Cache'lenmiş veriler offline modda gösterilir
- Online olduğunda otomatik sync yapılır
- Kullanıcı tercihleri her zaman yerelde tutulur

