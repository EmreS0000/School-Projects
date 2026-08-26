# 🔷 RIVERPOD STATE YÖNETİMİ ÖRNEĞİ

## 📖 Riverpod Nedir?

Riverpod, Flutter için modern ve güçlü bir state management çözümüdür. Provider'ın geliştirilmiş versiyonudur.

### ✨ Avantajları:
- ✅ Compile-time safety (derleme zamanında hata yakalar)
- ✅ BuildContext'e ihtiyaç duymaz
- ✅ Test edilebilir
- ✅ Provider'ları her yerden okuyabilirsiniz
- ✅ Auto-dispose (otomatik temizlik)

## 🎯 Bu Örnekte Neler Var?

### 1. **StateProvider** - Basit Counter
   - En basit state yönetimi
   - Sayı artırma/azaltma
   - Gerçek zamanlı güncelleme

### 2. **StateNotifierProvider** - Todo Listesi
   - Kompleks state yönetimi
   - Liste işlemleri (CRUD)
   - Immutable state pattern

### 3. **FutureProvider** - Async Veri
   - API'den veri çekme simülasyonu
   - Loading/Error handling
   - Otomatik yenileme

### 4. **StreamProvider** - Gerçek Zamanlı Veri
   - Zamanlayıcı örneği
   - Continuous updates
   - Stream dinleme

## 📦 Gerekli Paketler

```yaml
dependencies:
  flutter_riverpod: ^2.5.1
```

## 🚀 Kullanım

1. `main.dart`'ta `ProviderScope` ile uygulamayı sarmalayın
2. Provider'ları tanımlayın
3. `ConsumerWidget` veya `Consumer` ile okuyun
4. `ref.read()` ve `ref.watch()` ile state'e erişin

## 📝 Kod Yapısı

```
lib/examples/1_riverpod/
├── README.md (bu dosya)
├── main_riverpod.dart (ana uygulama)
├── providers/
│   ├── counter_provider.dart (StateProvider)
│   ├── todo_provider.dart (StateNotifierProvider)
│   ├── user_provider.dart (FutureProvider)
│   └── timer_provider.dart (StreamProvider)
├── models/
│   ├── todo_model.dart
│   └── user_model.dart
└── screens/
    ├── riverpod_home_screen.dart
    ├── counter_screen.dart
    ├── todo_screen.dart
    ├── user_screen.dart
    └── timer_screen.dart
```

## 🔑 Önemli Kavramlar

### ref.watch() vs ref.read()
- **watch()**: Widget'ı yeniden build eder (UI'da kullanın)
- **read()**: Sadece değeri okur (event handler'larda kullanın)

### StateNotifier
- Immutable state için kullanılır
- Karmaşık state mantığını kapsüller
- Test edilebilir business logic

### autoDispose
- Kullanılmayan provider'ları otomatik temizler
- Memory leak'leri önler
- `.autoDispose` modifier ile aktifleşir

## 🎓 Öğretilenler

1. ✅ Provider türleri ve kullanımları
2. ✅ State management best practices
3. ✅ Async operations handling
4. ✅ Testing için yapı
5. ✅ Performance optimization
