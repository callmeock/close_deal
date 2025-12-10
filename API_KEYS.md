# API Keys Yapılandırması

Bu dosyada uygulamanın çalışması için gerekli API key'lerin nerede güncelleneceği belirtilmiştir.

## Google Maps API Key

### Android
**Dosya:** `android/app/src/main/AndroidManifest.xml`

Satır 31-32'deki `YOUR_API_KEY_HERE` kısmını kendi Google Maps API key'inizle değiştirin:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY_HERE" />
```

### iOS
**Dosya:** `ios/Runner/AppDelegate.swift`

Satır 11'deki `YOUR_API_KEY_HERE` kısmını kendi Google Maps API key'inizle değiştirin:

```swift
GMSServices.provideAPIKey("YOUR_API_KEY_HERE")
```

## Google Maps API Key Nasıl Alınır?

1. [Google Cloud Console](https://console.cloud.google.com/)'a gidin
2. Yeni bir proje oluşturun veya mevcut projeyi seçin
3. "APIs & Services" > "Library" bölümüne gidin
4. Şu API'leri etkinleştirin:
   - **Maps SDK for Android**
   - **Maps SDK for iOS**
5. "APIs & Services" > "Credentials" bölümüne gidin
6. "Create Credentials" > "API Key" seçin
7. Oluşturulan API key'i kopyalayın
8. API key'i kısıtlayın (önerilir):
   - Application restrictions: Android apps / iOS apps
   - API restrictions: Sadece Maps API'leri

## Not

API key'lerinizi bu dosyaya veya git repository'nize commit etmeyin. 
Güvenlik için API key'leri environment variable olarak saklamayı düşünün.

