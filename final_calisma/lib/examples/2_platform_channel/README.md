# 📱 PLATFORM CHANNEL - NATIVE KOD KULLANIMI

## 📖 Platform Channel Nedir?

Platform Channel, Flutter ile native platform (Android/iOS/Windows) kodu arasında iletişim kurmanızı sağlar.

### ✨ Ne Zaman Kullanılır?
- 📱 Native API'lere erişim (Bluetooth, NFC, vb.)
- 🔋 Batarya durumu okuma
- 📸 Kamera/Galeri doğrudan erişimi
- 📍 Konum servisleri
- 🔔 Native bildirimler
- 💾 Native veritabanları
- 🎵 Platform-specific özellikler

## 🎯 Bu Örnekte Neler Var?

### 1. **MethodChannel** - Metod Çağrısı
   - Flutter → Native metod çağırma
   - Native → Flutter'a değer döndürme
   - Async operasyonlar

### 2. **EventChannel** - Sürekli Veri Akışı
   - Native → Flutter stream
   - Batarya seviyesi izleme örneği
   - Gerçek zamanlı güncellemeler

### 3. **BasicMessageChannel** - Serbest Mesajlaşma
   - İki yönlü iletişim
   - Custom data transfer

## 📦 Örnekler

### Android Örnekleri:
1. ✅ Batarya seviyesi okuma
2. ✅ Cihaz bilgileri alma
3. ✅ Toast mesajı gösterme
4. ✅ Vibration (titreşim)
5. ✅ Batarya değişim stream'i

### iOS Örnekleri:
1. ✅ Batarya seviyesi okuma
2. ✅ Cihaz bilgileri alma
3. ✅ Haptic feedback
4. ✅ System info

### Windows Örneği:
1. ✅ Sistem bilgileri

## 🔧 Kurulum

Herhangi bir ek paket gerekmez! Platform channel'lar Flutter SDK'ya dahildir.

## 📁 Kod Yapısı

```
lib/examples/2_platform_channel/
├── README.md (bu dosya)
├── main_platform.dart
├── services/
│   ├── battery_service.dart
│   ├── device_info_service.dart
│   └── vibration_service.dart
├── screens/
│   ├── platform_home_screen.dart
│   ├── battery_screen.dart
│   ├── device_info_screen.dart
│   └── vibration_screen.dart
└── android/
    └── MainActivity.kt (Native Android kodu)
└── ios/
    └── AppDelegate.swift (Native iOS kodu)
```

## 🔑 Temel Kavramlar

### MethodChannel
```dart
static const platform = MethodChannel('com.example/channel');

// Native metod çağır
final result = await platform.invokeMethod('methodName', arguments);
```

### EventChannel
```dart
static const eventChannel = EventChannel('com.example/events');

// Stream dinle
eventChannel.receiveBroadcastStream().listen((data) {
  print('Native data: $data');
});
```

## ⚠️ Önemli Notlar

1. **Channel İsimleri**: Benzersiz olmalı (reverse domain)
2. **Platform Kontrolü**: Her platformda farklı implement edilmeli
3. **Error Handling**: Try-catch ile hata yönetimi şart
4. **Codec**: Standart veri tipleri (int, String, List, Map)
5. **Threading**: UI thread'de çalışır, uzun işlemler için background thread kullanın

## 🎓 Öğretilenler

1. ✅ MethodChannel kullanımı
2. ✅ EventChannel ile stream oluşturma
3. ✅ Android native kod (Kotlin)
4. ✅ iOS native kod (Swift)
5. ✅ Error handling
6. ✅ Platform-specific kod yazma
7. ✅ Native API'lerle çalışma

## 🚀 Çalıştırma

```bash
# Android için
flutter run

# iOS için (Mac gerekli)
flutter run -d ios

# Windows için
flutter run -d windows
```

## 📚 Örnek Kullanım Senaryoları

- **E-ticaret**: Native ödeme sistemleri
- **Sağlık**: Adım sayar, kalp hızı sensörü
- **IoT**: Bluetooth LE, NFC okuma
- **Medya**: Native video/ses işleme
- **Güvenlik**: Biyometrik kimlik doğrulama
