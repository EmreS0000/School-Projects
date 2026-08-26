import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';

/// ============================================
/// FUTUREPROVIDER - ASYNC DATA YÖNETİMİ
/// ============================================
/// 
/// FutureProvider, asenkron veri yüklemek için kullanılır.
/// API çağrıları, veritabanı sorguları gibi işlemler için idealdir.
/// 
/// KULLANIM ALANLARI:
/// - API'den veri çekme
/// - Veritabanı sorguları
/// - File okuma
/// - Tek seferlik async işlemler

/// Fake API servisi
class UserService {
  /// Kullanıcıları getir (API simülasyonu)
  Future<List<UserModel>> fetchUsers() async {
    // API çağrısı simülasyonu
    await Future.delayed(const Duration(seconds: 2));
    
    // Fake data
    return [
      UserModel(id: 1, name: 'Ahmet Yılmaz', email: 'ahmet@example.com', avatar: '👨'),
      UserModel(id: 2, name: 'Ayşe Demir', email: 'ayse@example.com', avatar: '👩'),
      UserModel(id: 3, name: 'Mehmet Kaya', email: 'mehmet@example.com', avatar: '🧑'),
      UserModel(id: 4, name: 'Fatma Şahin', email: 'fatma@example.com', avatar: '👩‍🦰'),
    ];
  }

  /// Tek kullanıcı getir
  Future<UserModel> fetchUserById(int id) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return UserModel(
      id: id,
      name: 'User $id',
      email: 'user$id@example.com',
      avatar: '👤',
    );
  }
}

/// UserService provider
final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

/// ============================================
/// FUTUREPROVIDER ÖRNEKLERI
/// ============================================

/// 1. Basit FutureProvider
final usersProvider = FutureProvider<List<UserModel>>((ref) async {
  final userService = ref.read(userServiceProvider);
  return await userService.fetchUsers();
});

/// 2. Parametreli FutureProvider (Family)
final userByIdProvider = FutureProvider.family<UserModel, int>((ref, id) async {
  final userService = ref.read(userServiceProvider);
  return await userService.fetchUserById(id);
});

/// 3. AutoDispose FutureProvider
/// Kullanılmadığında otomatik temizlenir
final autoDisposeUsersProvider = FutureProvider.autoDispose<List<UserModel>>((ref) async {
  print('🟢 Users yükleniyor...');
  
  ref.onDispose(() {
    print('🔴 Users provider temizlendi');
  });
  
  final userService = ref.read(userServiceProvider);
  return await userService.fetchUsers();
});

/// 4. Yenilenebilir Provider
/// Manuel refresh için
class RefreshableUsersNotifier extends StateNotifier<AsyncValue<List<UserModel>>> {
  RefreshableUsersNotifier(this.ref) : super(const AsyncValue.loading()) {
    _fetchUsers();
  }

  final Ref ref;

  Future<void> _fetchUsers() async {
    state = const AsyncValue.loading();
    
    try {
      final userService = ref.read(userServiceProvider);
      final users = await userService.fetchUsers();
      state = AsyncValue.data(users);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  /// Manuel yenile
  Future<void> refresh() async {
    await _fetchUsers();
  }
}

final refreshableUsersProvider = 
    StateNotifierProvider<RefreshableUsersNotifier, AsyncValue<List<UserModel>>>((ref) {
  return RefreshableUsersNotifier(ref);
});

/// ============================================
/// KULLANIM ÖRNEKLERİ
/// ============================================

/// 1. FUTUREPROIVDER OKUMA (Widget içinde)
/// ```dart
/// class UserListWidget extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final usersAsync = ref.watch(usersProvider);
///     
///     return usersAsync.when(
///       data: (users) => ListView.builder(
///         itemCount: users.length,
///         itemBuilder: (context, index) => ListTile(
///           title: Text(users[index].name),
///         ),
///       ),
///       loading: () => CircularProgressIndicator(),
///       error: (error, stack) => Text('Error: $error'),
///     );
///   }
/// }
/// ```

/// 2. PARAMETRELİ KULLANIM
/// ```dart
/// final userAsync = ref.watch(userByIdProvider(1));
/// ```

/// 3. MANUEL REFRESH
/// ```dart
/// // Basit refresh
/// ref.refresh(usersProvider);
/// 
/// // StateNotifier ile refresh
/// ref.read(refreshableUsersProvider.notifier).refresh();
/// ```

/// 4. INVALIDATE (Yeniden yükle)
/// ```dart
/// ref.invalidate(usersProvider);
/// ```
