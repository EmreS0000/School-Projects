import 'package:flutter/material.dart';
// Import tüm örnekler
import 'examples/1_riverpod/main_riverpod.dart';
import 'examples/2_platform_channel/main_platform.dart';
import 'examples/3_http/main_http.dart';
import 'examples/4_custom_widgets/main_widgets.dart';

void main() {
  runApp(const MainMenuApp());
}

class MainMenuApp extends StatelessWidget {
  const MainMenuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Örnekler',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MainMenuScreen(),
    );
  }
}

class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Örnek Uygulamalar'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Başlık Kartı
          Card(
            elevation: 0,
            color: Colors.deepPurple[50],
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                children: [
                  Icon(Icons.flutter_dash, size: 64, color: Colors.deepPurple),
                  SizedBox(height: 12),
                  Text(
                    'Flutter Detaylı Örnekler',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Her biri ayrı çalışan detaylı örnek uygulamalar',
                    style: TextStyle(color: Colors.black54),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Örnek 1: Riverpod
          _ExampleCard(
            number: '1',
            title: 'Riverpod State Management',
            description: 'StateProvider, StateNotifierProvider, FutureProvider, StreamProvider örnekleri',
            icon: Icons.layers,
            color: Colors.deepPurple,
            tags: ['State Management', 'Counter', 'Todo', 'Async'],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) {
                    runRiverpodExample();
                    return Container(); // Riverpod kendi uygulamasını çalıştırır
                  },
                ),
              );
            },
          ),

          // Örnek 2: Platform Channel
          _ExampleCard(
            number: '2',
            title: 'Platform Channel (Native Code)',
            description: 'MethodChannel, EventChannel ile Android/iOS native kod kullanımı',
            icon: Icons.phone_android,
            color: Colors.teal,
            tags: ['Native', 'Battery', 'Device Info', 'Vibration'],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) {
                    runPlatformExample();
                    return Container();
                  },
                ),
              );
            },
          ),

          // Örnek 3: HTTP
          _ExampleCard(
            number: '3',
            title: 'HTTP & REST API',
            description: 'GET, POST, PUT, DELETE istekleri, JSON parsing, API entegrasyonu',
            icon: Icons.cloud,
            color: Colors.indigo,
            tags: ['REST API', 'HTTP', 'JSON', 'CRUD'],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) {
                    runHttpExample();
                    return Container();
                  },
                ),
              );
            },
          ),

          // Örnek 4: Custom Widgets
          _ExampleCard(
            number: '4',
            title: 'Custom Widget Tasarımı',
            description: 'Yeniden kullanılabilir özel widget bileşenleri oluşturma',
            icon: Icons.widgets,
            color: Colors.pink,
            tags: ['UI', 'Widgets', 'Reusable', 'Design'],
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) {
                    runCustomWidgetsExample();
                    return Container();
                  },
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Bilgi Kartı
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Nasıl Kullanılır?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildInfoItem('Her örnek bağımsız çalışır'),
                  _buildInfoItem('Her klasörde README.md detaylı açıklama içerir'),
                  _buildInfoItem('Örnekler arasında geçiş yapabilirsiniz'),
                  _buildInfoItem('Tüm kodlar yorumlarla açıklanmıştır'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _ExampleCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> tags;
  final VoidCallback onTap;

  const _ExampleCard({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.tags,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Numara badge
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, color: color, size: 28),
                  ),
                  const Spacer(),
                  Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 18),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
