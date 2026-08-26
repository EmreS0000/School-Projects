import 'package:flutter/material.dart';
import 'screens/http_home_screen.dart';

void runHttpExample() {
  runApp(const HttpExampleApp());
}

class HttpExampleApp extends StatelessWidget {
  const HttpExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HTTP Örneği',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HttpHomeScreen(),
    );
  }
}

/// GEREKLI PAKETLER:
/// 
/// pubspec.yaml:
/// ```yaml
/// dependencies:
///   http: ^1.2.0
/// ```
/// 
/// Kurulum: flutter pub get
