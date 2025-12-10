# Google Maps Kurulum Rehberi

Harita özelliğini kullanmak için Google Maps API key yapılandırması gereklidir.

## Adımlar

### 1. Google Cloud Console'da API Key Oluşturma

1. [Google Cloud Console](https://console.cloud.google.com/)'a gidin
2. Yeni bir proje oluşturun veya mevcut projeyi seçin
3. "APIs & Services" > "Library" bölümüne gidin
4. Şu API'leri etkinleştirin:
   - **Maps SDK for Android**
   - **Maps SDK for iOS**
   - **Maps JavaScript API** (web için)

### 2. API Key Oluşturma

1. "APIs & Services" > "Credentials" bölümüne gidin
2. "Create Credentials" > "API Key" seçin
3. Oluşturulan API key'i kopyalayın
4. API key'i kısıtlayın (önerilir):
   - Application restrictions: Android apps / iOS apps
   - API restrictions: Sadece Maps API'leri

### 3. Android Yapılandırması

1. `android/app/src/main/AndroidManifest.xml` dosyasını açın
2. `<application>` tag'i içine ekleyin:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE"/>
```

3. Package name'i kontrol edin (genellikle `com.example.closeDeal`)

### 4. iOS Yapılandırması

1. `ios/Runner/AppDelegate.swift` dosyasını açın
2. Import ekleyin:

```swift
import GoogleMaps
```

3. `application(_:didFinishLaunchingWithOptions:)` metoduna ekleyin:

```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

### 5. Test

Uygulamayı çalıştırın ve harita ekranının açıldığını kontrol edin.

## Not

API key olmadan uygulama çalışacaktır ancak harita görünmeyecektir. 
Harita özelliğini kullanmak için yukarıdaki adımları tamamlamanız gerekmektedir.

## Fiyatlandırma

Google Maps Platform ücretsiz kullanım limitleri:
- **Android**: Aylık $200 kredi (yaklaşık 28,000 harita yükleme)
- **iOS**: Aylık $200 kredi (yaklaşık 28,000 harita yükleme)

Çoğu küçük-orta ölçekli uygulama için ücretsiz limit yeterlidir.

