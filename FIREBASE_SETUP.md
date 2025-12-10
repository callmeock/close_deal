# Firebase Kurulum Rehberi

Google Sign-In özelliğini kullanmak için Firebase yapılandırması gereklidir.

## Adımlar

### 1. Firebase Console'da Proje Oluşturma

1. [Firebase Console](https://console.firebase.google.com/)'a gidin
2. "Add project" butonuna tıklayın
3. Proje adını girin ve devam edin
4. Google Analytics'i etkinleştirin (opsiyonel)
5. Projeyi oluşturun

### 2. Android Yapılandırması

1. Firebase Console'da Android uygulaması ekleyin
2. Package name: `com.example.closeDeal` (veya kendi package name'iniz)
3. `google-services.json` dosyasını indirin
4. Dosyayı `android/app/` klasörüne kopyalayın
5. `android/build.gradle` dosyasına ekleyin:
   ```gradle
   dependencies {
       classpath 'com.google.gms:google-services:4.4.0'
   }
   ```
6. `android/app/build.gradle` dosyasının sonuna ekleyin:
   ```gradle
   apply plugin: 'com.google.gms.google-services'
   ```

### 3. iOS Yapılandırması

1. Firebase Console'da iOS uygulaması ekleyin
2. Bundle ID: `com.example.closeDeal` (veya kendi bundle ID'niz)
3. `GoogleService-Info.plist` dosyasını indirin
4. Dosyayı Xcode'da `ios/Runner/` klasörüne ekleyin
5. Xcode'da "Copy items if needed" seçeneğini işaretleyin

### 4. Google Sign-In Yapılandırması

1. Firebase Console'da Authentication > Sign-in method'a gidin
2. Google'ı etkinleştirin
3. Support email adresini girin
4. Kaydedin

### 5. SHA-1 Fingerprint (Android için)

```bash
cd android
./gradlew signingReport
```

SHA-1 değerini Firebase Console > Project Settings > Your apps > Android app'e ekleyin.

## Not

Firebase yapılandırması yapılmadan uygulama çalışacaktır ancak Google Sign-In çalışmayacaktır. 
Uygulama Firebase olmadan da çalışır, sadece Google Sign-In özelliği devre dışı kalır.

