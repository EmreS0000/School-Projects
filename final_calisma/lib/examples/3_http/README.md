# 🌐 HTTP & REST API ÖRNEĞİ

## 📖 HTTP Nedir?

HTTP (Hypertext Transfer Protocol), web servisleri ile iletişim kurmak için kullanılan standarttır.

### ✨ Ne Zaman Kullanılır?
- 🌐 REST API'lerden veri çekme
- 📤 Sunucuya veri gönderme
- 🔄 CRUD işlemleri (Create, Read, Update, Delete)
- 🔐 Authentication & Authorization
- 📁 Dosya upload/download
- 📊 Real-time data synchronization

## 🎯 Bu Örnekte Neler Var?

### 1. **http Package** - Temel HTTP İstekleri
   - GET - Veri çekme
   - POST - Veri gönderme
   - PUT - Veri güncelleme
   - DELETE - Veri silme

### 2. **dio Package** - Gelişmiş HTTP İstekleri
   - Interceptors
   - File upload/download
   - Request/Response logging
   - Error handling
   - Timeout configuration

### 3. **JSONPlaceholder API** - Ücretsiz Test API
   - Kullanıcı listesi
   - Post işlemleri
   - Comment sistemi
   - Todo uygulaması

### 4. **Best Practices**
   - Repository pattern
   - Error handling
   - Loading states
   - Caching strategies

## 📦 Gerekli Paketler

```yaml
dependencies:
  http: ^1.2.0
  dio: ^5.4.0
```

## 🔗 Kullanılan API'ler

### JSONPlaceholder (Fake REST API)
- Base URL: https://jsonplaceholder.typicode.com
- Endpoints:
  - `/users` - Kullanıcılar
  - `/posts` - Gönderiler
  - `/comments` - Yorumlar
  - `/todos` - Yapılacaklar

### ReqRes (Mock API)
- Base URL: https://reqres.in/api
- Endpoints:
  - `/users` - Kullanıcı listesi
  - `/users/{id}` - Tek kullanıcı

## 📁 Kod Yapısı

```
lib/examples/3_http/
├── README.md (bu dosya)
├── main_http.dart
├── models/
│   ├── user_model.dart
│   ├── post_model.dart
│   └── comment_model.dart
├── services/
│   ├── api_service.dart (http package)
│   ├── dio_service.dart (dio package)
│   └── repository.dart
├── providers/
│   ├── users_provider.dart
│   └── posts_provider.dart
└── screens/
    ├── http_home_screen.dart
    ├── users_screen.dart
    ├── posts_screen.dart
    └── post_detail_screen.dart
```

## 🔑 Temel Kavramlar

### GET Request
```dart
final response = await http.get(Uri.parse('https://api.example.com/users'));
if (response.statusCode == 200) {
  final data = jsonDecode(response.body);
}
```

### POST Request
```dart
final response = await http.post(
  Uri.parse('https://api.example.com/users'),
  headers: {'Content-Type': 'application/json'},
  body: jsonEncode({'name': 'Ahmet', 'email': 'ahmet@example.com'}),
);
```

### Error Handling
```dart
try {
  final response = await http.get(uri);
} on SocketException {
  // İnternet bağlantısı yok
} on TimeoutException {
  // Zaman aşımı
} on HttpException {
  // HTTP hatası
}
```

## 🎓 Öğretilenler

1. ✅ HTTP package kullanımı
2. ✅ Dio advanced features
3. ✅ REST API entegrasyonu
4. ✅ JSON serialization
5. ✅ Error handling patterns
6. ✅ Loading & Empty states
7. ✅ Repository pattern
8. ✅ API interceptors
9. ✅ Pagination
10. ✅ Refresh mechanism

## 🚀 Çalıştırma

```bash
flutter pub get
flutter run
```

## 💡 İpuçları

1. **API Key Güvenliği**: API key'leri .env dosyasında saklayın
2. **Timeout**: Uzun süren istekler için timeout ekleyin
3. **Caching**: Sık kullanılan verileri cache'leyin
4. **Retry Logic**: Başarısız istekleri tekrar deneyin
5. **Logging**: Development'ta request/response logla
6. **Error Messages**: Kullanıcı dostu hata mesajları gösterin

## 🎯 Gerçek Dünya Kullanımları

- **E-ticaret**: Ürün listesi, sepet işlemleri
- **Sosyal Medya**: Post, comment, like
- **Blog**: Makale okuma/yazma
- **Chat**: Mesajlaşma API'si
- **Dashboard**: İstatistik verileri
