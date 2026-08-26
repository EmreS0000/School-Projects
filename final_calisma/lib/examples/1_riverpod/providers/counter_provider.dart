import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ============================================
/// STATEDPROVIDER ÖRNEĞI - BASİT STATE YÖNETİMİ
/// ============================================
/// 
/// StateProvider, basit değerler için kullanılır.
/// Örnek: int, String, bool gibi primitive tipler
/// 
/// KULLANIM ALANLARI:
/// - Counter
/// - Toggle switch
/// - Basit form alanları
/// - Seçili index

/// Counter için StateProvider
final counterProvider = StateProvider<int>((ref) {
  // İlk değer 0
  return 0;
});

/// Otomatik temizlenen counter (autoDispose)
/// Widget dispose olduğunda state silinir
final autoDisposeCounterProvider = StateProvider.autoDispose<int>((ref) {
  print('🟢 Counter oluşturuldu');
  
  // Dispose callback
  ref.onDispose(() {
    print('🔴 Counter temizlendi');
  });
  
  return 0;
});

/// İsimli counter - Birden fazla counter için
final counterProvider2 = StateProvider<int>((ref) => 0);
final counterProvider3 = StateProvider<int>((ref) => 0);

/// ============================================
/// KULLANIM ÖRNEKLERİ
/// ============================================

/// 1. OKUMA (Widget içinde)
/// ```dart
/// class MyWidget extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final count = ref.watch(counterProvider);
///     return Text('Count: $count');
///   }
/// }
/// ```

/// 2. GÜNCELLEME
/// ```dart
/// // Artırma
/// ref.read(counterProvider.notifier).state++;
/// 
/// // Azaltma
/// ref.read(counterProvider.notifier).state--;
/// 
/// // Sıfırlama
/// ref.read(counterProvider.notifier).state = 0;
/// 
/// // Belirleme
/// ref.read(counterProvider.notifier).state = 100;
/// ```

/// 3. DİĞER PROVIDER'DAN OKUMA
/// ```dart
/// final doubleCounterProvider = Provider<int>((ref) {
///   final count = ref.watch(counterProvider);
///   return count * 2;
/// });
/// ```
