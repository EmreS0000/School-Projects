# Kurulum ve Çalıştırma Adımları (Türkçe)

Aşağıdaki adımlar uygulamayı yerel cihazınızda çalıştırmak için yeterlidir.

1. Ortamı Hazırlama
   - Flutter 3.x (stable) kurulu olmalı.
   - Android SDK ve bir Android cihaz/emülatör veya iOS cihaz/Bir Mac gereklidir.

2. Firebase Projesi Oluşturma
   - https://console.firebase.google.com adresinde yeni bir proje oluşturun.
   - Android ve iOS uygulamalarını ekleyin.
   - Android için `google-services.json` dosyasını `android/app/` klasörüne koyun.
   - iOS için `GoogleService-Info.plist` dosyasını `ios/Runner/` içine ekleyin.
   - Firestore'u etkinleştirin ve test aşamasında geniş okuma/yazma kuralları kullanabilirsiniz (üretime geçmeden önce güvenlik kurallarını yapılandırın).

3. Google Maps API Key
   - Google Cloud Console'da (https://console.cloud.google.com) yeni bir API anahtarı oluşturun.
   - `Maps SDK for Android` ve `Maps SDK for iOS` servislerini etkinleştirin.
   - Android: `android/app/src/main/AndroidManifest.xml` içinde `<meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_KEY"/>` satırını ekleyin.
   - iOS: `AppDelegate` içinde gerekli konfigürasyonu yapın (veya Info.plist'e anahtar ekleyin).

4. Bağımlılıkları Yükleme
   - Proje kökünde terminalde `flutter pub get` çalıştırın.

5. Çalıştırma
   - Android: `flutter run` veya VSCode/Android Studio'dan çalıştırın.
   - Cihaz üzerinde konum ve kamera izinlerini verin.

6. Notlar
   - İlk açılışta Firebase initialize edilir. Eğer `google-services.json` yoksa uygulama yine açılabilir ama Firestore bağlantısı çalışmaz.
   - Harita ve konum özellikleri cihaz üzerinde daha doğru çalışır.

Yardım: Hazırlamada takılırsanız, bana adım adım hangi noktada takıldığınızı söyleyin; ben size gereken dosya örneklerini ve tam kodları göstereceğim.
