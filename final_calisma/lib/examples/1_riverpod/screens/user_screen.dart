import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/user_provider.dart';

/// ============================================
/// USER SCREEN - FUTUREPROVIDER ÖRNEĞİ
/// ============================================

class UserScreen extends ConsumerWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // FutureProvider'ı watch et
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('FutureProvider - Users'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          // Yenileme butonu
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Provider'ı yeniden yükle
              ref.invalidate(usersProvider);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Bilgi kartı
          Card(
            margin: const EdgeInsets.all(16),
            color: Colors.green[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.cloud_download, color: Colors.green[700], size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FutureProvider',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Async veri yükleme örneği\nAPI simülasyonu - 2 saniye gecikme',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // AsyncValue.when ile state handling
          Expanded(
            child: usersAsync.when(
              // ✅ Data yüklendi
              data: (users) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(usersProvider);
                  // Yeni veri yüklenene kadar bekle
                  await ref.read(usersProvider.future);
                },
                child: ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Text(
                            user.avatar,
                            style: const TextStyle(fontSize: 24),
                          ),
                        ),
                        title: Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(user.email),
                        trailing: IconButton(
                          icon: const Icon(Icons.arrow_forward_ios),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UserDetailScreen(userId: user.id),
                              ),
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              // ⏳ Yükleniyor
              loading: () => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(
                      'Kullanıcılar yükleniyor...',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
              
              // ❌ Hata
              error: (error, stackTrace) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Hata: $error',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => ref.invalidate(usersProvider),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Tekrar Dene'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Manuel refresh
          ref.invalidate(usersProvider);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Kullanıcılar yenileniyor...'),
              duration: Duration(seconds: 1),
            ),
          );
        },
        backgroundColor: Colors.green,
        icon: const Icon(Icons.refresh),
        label: const Text('Yenile'),
      ),
    );
  }
}

/// ============================================
/// USER DETAIL SCREEN - FAMILY PROVIDER ÖRNEĞİ
/// ============================================

class UserDetailScreen extends ConsumerWidget {
  final int userId;

  const UserDetailScreen({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Parametreli FutureProvider kullanımı
    final userAsync = ref.watch(userByIdProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kullanıcı Detayı'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: userAsync.when(
        data: (user) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profil kartı
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.green,
                        child: Text(
                          user.avatar,
                          style: const TextStyle(fontSize: 48),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        user.email,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text('ID: ${user.id}'),
                        backgroundColor: Colors.green[100],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // İşlem butonları
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.message),
                      label: const Text('Mesaj'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.call),
                      label: const Text('Ara'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Text('Hata: $error'),
        ),
      ),
    );
  }
}

/// ============================================
/// ASYNCVALUE KULLANIM ÖRNEKLERİ
/// ============================================

class AsyncValueExamplesScreen extends ConsumerWidget {
  const AsyncValueExamplesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AsyncValue Kullanımları'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 1. when() metodu
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '1. when() Metodu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  usersAsync.when(
                    data: (users) => Text('${users.length} kullanıcı yüklendi'),
                    loading: () => const Text('Yükleniyor...'),
                    error: (e, s) => Text('Hata: $e'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 2. map() metodu
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '2. map() Metodu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  usersAsync.map(
                    data: (data) => Text('Data: ${data.value.length} items'),
                    loading: (_) => const Text('Loading state'),
                    error: (error) => Text('Error: ${error.error}'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 3. maybeWhen()
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '3. maybeWhen() Metodu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  usersAsync.maybeWhen(
                    data: (users) => Text('Yüklendi: ${users.length}'),
                    orElse: () => const Text('Diğer durumlar'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 4. hasValue, hasError
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '4. Durum Kontrolleri',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('hasValue: ${usersAsync.hasValue}'),
                  Text('hasError: ${usersAsync.hasError}'),
                  Text('isLoading: ${usersAsync.isLoading}'),
                  Text('isRefreshing: ${usersAsync.isRefreshing}'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
