# Kullanılan Paketler ve Nedenleri (Türkçe)

- firebase_core: Firebase başlatma için zorunlu.
- cloud_firestore: Uygulamanın ana uzak veritabanı olarak Firestore kullanmak için.
- firebase_auth: Kullanıcı yönetimi ve güvenlik (isteğe bağlı ama önerilir).
- flutter_riverpod: Modern, test edilebilir state management (MVVM benzeri yapı oluşturmak için).
- image_picker: Kamera ve galeriden fotoğraf seçimi (kamera gereksinimi için).
- permission_handler: Kamera, galeri, konum izinlerini kullanıcıdan istemek / kontrol etmek için.
- google_maps_flutter: Harita gösterimi ve marker yönetimi için.
- geolocator: Kullanıcının anlık konumunu almak ve konum izinleri ile çalışmak için.
- hive / hive_flutter: Yerel, hızlı, NoSQL cache — offline-first senaryolar için hafif bir çözüm.
- path_provider: Cihazdaki dosya yollarına erişmek (image cache, db dosyaları için).
- intl: Tarih/saat formatlama ve uluslararasılaştırma ihtiyaçları için.
- uuid: Benzersiz id oluşturma (lokal nesneler ve geçici id'ler için).

Her paket, uygulamanın gereksinimlerine doğrudan katkıda bulunur (örn. kamera, harita, offline cache).