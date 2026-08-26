import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/riverpod_home_screen.dart';

/// ============================================
/// RIVERPOD ÖRNEK UYGULAMASINI ÇALIŞTIRMAK İÇİN
/// ============================================
/// 
/// main.dart dosyasını şu şekilde güncelleyin:
/// 
/// ```dart
/// import 'package:flutter/material.dart';
/// import 'examples/1_riverpod/main_riverpod.dart';
/// 
/// void main() {
///   runRiverpodExample();
/// }
/// ```

void runRiverpodExample() {
  runApp(
    // ProviderScope - Riverpod'un root widget'ı
    // Tüm provider'lar bu scope içinde çalışır
    const ProviderScope(
      child: RiverpodExampleApp(),
    ),
  );
}

class RiverpodExampleApp extends StatelessWidget {
  const RiverpodExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Riverpod Örnek Uygulaması',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
        cardTheme: CardTheme(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const RiverpodHomeScreen(),
    );
  }
}

/// ============================================
/// RIVERPOD KURULUM
/// ============================================
/// 
/// pubspec.yaml dosyanıza ekleyin:
/// 
/// ```yaml
/// dependencies:
///   flutter:
///     sdk: flutter
///   flutter_riverpod: ^2.5.1
/// ```
/// 
/// Terminal'de çalıştırın:
/// ```
/// flutter pub get
/// ```

/// ============================================
/// TEMEL KAVRAMLAR
/// ============================================

/// 1. PROVIDER OLUŞTURMA
/// ```dart
/// final counterProvider = StateProvider<int>((ref) => 0);
/// ```

/// 2. PROVIDER OKUMA (ConsumerWidget)
/// ```dart
/// class MyWidget extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final count = ref.watch(counterProvider);
///     return Text('$count');
///   }
/// }
/// ```

/// 3. PROVIDER GÜNCELLEME
/// ```dart
/// ref.read(counterProvider.notifier).state++;
/// ```

/// 4. PROVIDER DİNLEME (Side effects için)
/// ```dart
/// ref.listen<int>(counterProvider, (previous, next) {
///   if (next >= 10) {
///     showDialog(...);
///   }
/// });
/// ```

/// ============================================
/// REF METODLARI
/// ============================================

/// ref.watch() - Widget'ı rebuild eder
/// ref.read() - Sadece değeri okur
/// ref.listen() - Side effects için callback
/// ref.refresh() - Provider'ı yeniden yükler
/// ref.invalidate() - Provider'ı invalide eder
