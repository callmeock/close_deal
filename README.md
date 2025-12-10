# Close Deal 🎯

Konum tabanlı kampanya ve indirim bildirim uygulaması. İlgilendiğiniz markaları seçin, mağazalarının yanından geçtiğinizde kampanyalardan otomatik haberdar olun!

## Özellikler ✨

- 📍 **Konum Tabanlı Bildirimler**: Seçtiğiniz markaların mağazalarının yanından geçtiğinizde otomatik bildirim alın
- 🏪 **Marka Seçimi**: İlgilendiğiniz markaları seçin ve sadece onların kampanyalarından haberdar olun
- 🎁 **Özel İndirimler**: Uygulamaya özel indirim kodları ve kampanyalar
- 🔔 **Akıllı Bildirimler**: Arka planda çalışan konum takibi ile hiçbir kampanyayı kaçırmayın
- 📱 **Modern Arayüz**: Kullanıcı dostu ve modern Material Design 3 arayüzü

## Nasıl Çalışır? 🚀

1. **Marka Seç**: İlgilendiğiniz markaları uygulamadan seçin
2. **Konum İzni Ver**: Yakındaki kampanyalardan haberdar olmak için konum izni verin
3. **Yakından Geç**: Seçtiğiniz markaların mağazalarının yanından geçtiğinizde otomatik bildirim alın
4. **İndirimleri Kullan**: Bildirimlerdeki indirim kodlarını kullanarak alışveriş yapın

## Teknik Detaylar 🔧

### Kullanılan Teknolojiler

- **Flutter**: Cross-platform mobil uygulama geliştirme
- **Geolocator**: Konum servisleri
- **Geofence Service**: Geofencing ve arka plan konum takibi
- **Local Notifications**: Yerel bildirimler
- **Provider**: State management
- **Shared Preferences**: Yerel veri saklama

### Proje Yapısı

```
lib/
├── models/          # Veri modelleri (Brand, Store, Campaign)
├── services/        # Servisler (Location, Notification, Brand)
├── providers/       # State management (BrandProvider)
└── screens/         # UI ekranları
    ├── home_screen.dart
    ├── brand_selection_screen.dart
    └── campaign_detail_screen.dart
```

## Kurulum 📦

1. Projeyi klonlayın:
```bash
git clone <repo-url>
cd close_deal
```

2. Bağımlılıkları yükleyin:
```bash
flutter pub get
```

3. Uygulamayı çalıştırın:
```bash
flutter run
```

## Gereksinimler 📋

- Flutter SDK 3.10.1 veya üzeri
- Android Studio / Xcode (platforma göre)
- Konum izinleri (uygulama için gerekli)

## İzinler 🔐

Uygulama aşağıdaki izinleri kullanır:

- **Konum İzni**: Yakındaki mağazaları tespit etmek için
- **Arka Plan Konum**: Uygulama kapalıyken de bildirim almak için
- **Bildirim İzni**: Kampanya bildirimleri için

## Gelecek Özellikler 🎯

- [ ] Harita entegrasyonu
- [ ] Favori kampanyalar
- [ ] Kampanya paylaşma
- [ ] QR kod ile indirim kullanımı
- [ ] Kullanıcı profili ve geçmiş
- [ ] Push notification desteği
- [ ] Backend API entegrasyonu

## Lisans 📄

Bu proje MIT lisansı altında lisanslanmıştır.

## Katkıda Bulunma 🤝

Katkılarınızı bekliyoruz! Lütfen pull request göndermeden önce issue açın.
