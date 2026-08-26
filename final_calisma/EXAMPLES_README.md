# 📚 FLUTTER DETAYLI ÖRNEK UYGULAMALAR

## 🎯 Proje Hakkında

Bu projede **4 farklı konuda detaylı Flutter örnekleri** bulunmaktadır. Her örnek **bağımsız** çalışır ve kendi içinde **eksiksiz bir uygulamadır**.

## 📂 Örnek Uygulamalar

### 1️⃣ Riverpod State Management
**Konum**: `lib/examples/1_riverpod/`

Flutter'ın modern state management çözümü Riverpod'un tüm özelliklerini içerir:
- ✅ **StateProvider** - Basit counter örneği
- ✅ **StateNotifierProvider** - Todo list CRUD işlemleri  
- ✅ **FutureProvider** - Async API simülasyonu
- ✅ **StreamProvider** - Gerçek zamanlı timer/clock

**Çalıştırmak için:**
```dart
// main.dart dosyasında:
import 'examples/1_riverpod/main_riverpod.dart';
void main() => runRiverpodExample();
```

---

### 2️⃣ Platform Channel (Native Kod)
**Konum**: `lib/examples/2_platform_channel/`

Flutter ile native platform (Android/iOS) kodu arasında iletişim:
- ✅ **MethodChannel** - Batarya seviyesi, cihaz bilgileri
- ✅ **EventChannel** - Batarya değişim stream'i
- ✅ **Vibration** - Titreşim kontrolü
- ✅ **Toast** - Android toast mesajları

**Çalıştırmak için:**
```dart
// main.dart dosyasında:
import 'examples/2_platform_channel/main_platform.dart';
void main() => runPlatformExample();
```

**Not**: Native kodlar için `android/app/src/main/kotlin/.../MainActivity.kt` ve `ios/Runner/AppDelegate.swift` dosyalarına örnek kodlar eklenmelidir.

---

### 3️⃣ HTTP & REST API
**Konum**: `lib/examples/3_http/`

REST API entegrasyonu ve HTTP istekleri:
- ✅ **GET** - Veri çekme
- ✅ **POST** - Veri gönderme
- ✅ **PUT** - Veri güncelleme
- ✅ **DELETE** - Veri silme
- ✅ **JSONPlaceholder** - Ücretsiz test API kullanımı

**Çalıştırmak için:**
```dart
// main.dart dosyasında:
import 'examples/3_http/main_http.dart';
void main() => runHttpExample();
```

---

### 4️⃣ Custom Widget Tasarımı
**Konum**: `lib/examples/4_custom_widgets/`

Yeniden kullanılabilir özel widget bileşenleri:
- ✅ **CustomButton** - Farklı stiller, loading state
- ✅ **CustomCard** - Gradient, shadow effects
- ✅ **CustomTextField** - Validation, icon support
- ✅ **CustomAvatar** - Image, initials, status indicator
- ✅ **CustomLoading** - Animasyonlu yükleme

**Çalıştırmak için:**
```dart
// main.dart dosyasında:
import 'examples/4_custom_widgets/main_widgets.dart';
void main() => runCustomWidgetsExample();
```

---

## 🚀 Kurulum

### 1. Paketleri yükleyin:
```bash
flutter pub get
```

### 2. Uygulamayı çalıştırın:

**Seçenek A**: Ana menüden seçim yapın
```dart
// main.dart
import 'lib/main_examples.dart';
void main() => runApp(const MainMenuApp());
```

**Seçenek B**: Doğrudan bir örneği çalıştırın
```dart
// main.dart - Örnek: Riverpod
import 'examples/1_riverpod/main_riverpod.dart';
void main() => runRiverpodExample();
```

### 3. Çalıştırın:
```bash
flutter run
```

---

## 📦 Gerekli Paketler

```yaml
dependencies:
  flutter_riverpod: ^2.5.1  # State management
  http: ^1.2.0              # HTTP istekleri
  sqflite: ^2.4.2           # Yerel veritabanı
  path: ^1.9.1              # Path utilities
```

---

## 📖 Detaylı Dokümantasyon

Her örnek klasöründe **README.md** dosyası bulunur:
- `lib/examples/1_riverpod/README.md`
- `lib/examples/2_platform_channel/README.md`
- `lib/examples/3_http/README.md`
- `lib/examples/4_custom_widgets/README.md`

Bu dosyalarda:
- ✅ Detaylı açıklamalar
- ✅ Kod örnekleri
- ✅ Kullanım senaryoları
- ✅ Best practices
- ✅ Yaygın hatalar ve çözümleri

---

## 🎓 Öğrenilen Konular

### State Management (Riverpod)
- Provider türleri ve kullanımları
- Async state yönetimi
- Stream handling
- Provider composition

### Native Kod (Platform Channel)
- MethodChannel kullanımı
- EventChannel ile stream
- Android (Kotlin) native kod
- iOS (Swift) native kod
- Error handling

### HTTP & API
- REST API entegrasyonu
- JSON serialization
- Error handling
- Loading states
- Repository pattern

### Custom Widgets
- Widget composition
- Reusable components
- Theme integration
- Animation
- Best practices

---

## 🔧 Proje Yapısı

```
lib/
├── main.dart                    # Mevcut todo uygulaması
├── main_examples.dart           # Ana menü (tüm örnekler)
├── examples/
│   ├── 1_riverpod/
│   │   ├── README.md
│   │   ├── main_riverpod.dart
│   │   ├── models/
│   │   ├── providers/
│   │   └── screens/
│   ├── 2_platform_channel/
│   │   ├── README.md
│   │   ├── main_platform.dart
│   │   ├── services/
│   │   └── screens/
│   ├── 3_http/
│   │   ├── README.md
│   │   ├── main_http.dart
│   │   ├── models/
│   │   ├── services/
│   │   └── screens/
│   └── 4_custom_widgets/
│       ├── README.md
│       ├── main_widgets.dart
│       ├── widgets/
│       └── screens/
├── models/
├── pages/
└── services/
```

---

## 💡 İpuçları

1. **Her örnek bağımsızdır** - İstediğiniz sırayla inceleyebilirsiniz
2. **Kodlar yorumludur** - Her satır açıklamalıdır
3. **README'leri okuyun** - Detaylı bilgi için
4. **Kopyala-yapıştır** - Kodları kendi projelerinizde kullanabilirsiniz
5. **Özelleştirin** - İhtiyacınıza göre düzenleyin

---

## 🎯 Gerçek Dünya Kullanımları

Bu örneklerdeki teknikler şu tür uygulamalarda kullanılır:
- 📱 E-ticaret uygulamaları
- 💬 Sosyal medya platformları  
- 📊 Dashboard ve analytics
- 🏥 Sağlık ve fitness apps
- 🎮 Oyun uygulamaları
- 📰 Haber ve blog platformları

---

## 📞 Destek

Her örnek için ayrı README dosyalarında detaylı açıklamalar bulabilirsiniz.

**Faydalı Bağlantılar:**
- [Flutter Dokümantasyonu](https://flutter.dev/docs)
- [Riverpod Dokümantasyonu](https://riverpod.dev)
- [HTTP Package](https://pub.dev/packages/http)
- [Platform Channels](https://flutter.dev/docs/development/platform-integration/platform-channels)

---

Başarılar! 🚀
