import 'package:flutter/material.dart';
import 'screens/platform_home_screen.dart';

/// ============================================
/// PLATFORM CHANNEL ÖRNEK UYGULAMASINI ÇALIŞTIRMAK İÇİN
/// ============================================
/// 
/// main.dart dosyasını şu şekilde güncelleyin:
/// 
/// ```dart
/// import 'package:flutter/material.dart';
/// import 'examples/2_platform_channel/main_platform.dart';
/// 
/// void main() {
///   runPlatformExample();
/// }
/// ```

void runPlatformExample() {
  runApp(const PlatformExampleApp());
}

class PlatformExampleApp extends StatelessWidget {
  const PlatformExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Platform Channel Örneği',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PlatformHomeScreen(),
    );
  }
}

/// ============================================
/// NATIVE KOD ENTEGRASYONU
/// ============================================
/// 
/// 1. ANDROID:
///    android/app/src/main/kotlin/.../MainActivity.kt dosyasını düzenleyin
///    Native kodları battery_service.dart ve device_info_service.dart
///    dosyalarındaki yorumlarda bulabilirsiniz.
/// 
/// 2. iOS:
///    ios/Runner/AppDelegate.swift dosyasını düzenleyin
///    Swift native kodlar battery_service.dart dosyasındadır.
/// 
/// 3. WINDOWS:
///    Windows için C++ kod gereklidir (opsiyonel)

/// ============================================
/// ÖNEMLİ NOTLAR
/// ============================================
/// 
/// • Channel isimleri benzersiz olmalı (reverse domain notation)
/// • Her platform için ayrı implement gerekebilir
/// • Error handling mutlaka yapılmalı
/// • Platform check'leri unutmayın (Platform.isAndroid, Platform.isIOS)
/// • Permissions için gerekli izinleri manifestlere ekleyin
