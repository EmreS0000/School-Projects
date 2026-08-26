import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/counter_screen.dart';
import 'screens/todo_screen.dart';
import 'screens/user_screen.dart';
import 'screens/timer_screen.dart';

/// ============================================
/// RIVERPOD ÖRNEK UYGULAMASI
/// ============================================
/// 
/// Bu uygulama Riverpod'un tüm özelliklerini gösterir:
/// - StateProvider (Counter)
/// - StateNotifierProvider (Todo List)
/// - FutureProvider (User List)
/// - StreamProvider (Timer/Clock)

class RiverpodHomeScreen extends StatelessWidget {
  const RiverpodHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riverpod Örnekleri'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Başlık
          const Card(
            color: Color(0xFFE3F2FD),
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.library_books, size: 48, color: Colors.blue),
                  SizedBox(height: 8),
                  Text(
                    'Riverpod State Management',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Flutter için modern state yönetimi çözümü',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Provider türleri açıklama
          const Text(
            'Provider Türleri',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          // 1. StateProvider
          _buildExampleCard(
            context,
            icon: Icons.plus_one,
            title: 'StateProvider',
            description: 'Basit state yönetimi\nCounter örneği',
            color: Colors.blue,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CounterScreen()),
            ),
            features: [
              '✓ Basit değerler için',
              '✓ int, String, bool',
              '✓ Hızlı güncelleme',
            ],
          ),

          const SizedBox(height: 12),

          // 2. StateNotifierProvider
          _buildExampleCard(
            context,
            icon: Icons.list_alt,
            title: 'StateNotifierProvider',
            description: 'Kompleks state yönetimi\nTodo List örneği',
            color: Colors.purple,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TodoScreen()),
            ),
            features: [
              '✓ Liste işlemleri (CRUD)',
              '✓ Immutable pattern',
              '✓ Business logic',
            ],
          ),

          const SizedBox(height: 12),

          // 3. FutureProvider
          _buildExampleCard(
            context,
            icon: Icons.cloud_download,
            title: 'FutureProvider',
            description: 'Async veri yönetimi\nAPI çağrıları örneği',
            color: Colors.green,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const UserScreen()),
            ),
            features: [
              '✓ API entegrasyonu',
              '✓ Loading/Error handling',
              '✓ Otomatik cache',
            ],
          ),

          const SizedBox(height: 12),

          // 4. StreamProvider
          _buildExampleCard(
            context,
            icon: Icons.stream,
            title: 'StreamProvider',
            description: 'Sürekli veri akışı\nTimer/Clock örneği',
            color: Colors.orange,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TimerScreen()),
            ),
            features: [
              '✓ Gerçek zamanlı veri',
              '✓ Stream dinleme',
              '✓ Continuous updates',
            ],
          ),

          const SizedBox(height: 24),

          // Özellikler
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber),
                      SizedBox(width: 8),
                      Text(
                        'Riverpod Avantajları',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildFeature('Compile-time safety'),
                  _buildFeature('BuildContext\'e ihtiyaç yok'),
                  _buildFeature('Kolay test edilebilir'),
                  _buildFeature('Auto-dispose'),
                  _buildFeature('Provider composition'),
                  _buildFeature('DevTools desteği'),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Dokümantasyon linki
          Card(
            color: Colors.blue[50],
            child: InkWell(
              onTap: () {
                // Dokümantasyon açılabilir
              },
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.menu_book, color: Colors.blue),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Dokümantasyon',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'riverpod.dev',
                            style: TextStyle(color: Colors.blue),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 16),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExampleCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required VoidCallback onTap,
    required List<String> features,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),

              const SizedBox(width: 16),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...features.map((feature) => Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            feature,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                          ),
                        )),
                  ],
                ),
              ),

              // Arrow
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 20),
          const SizedBox(width: 8),
          Text(text),
        ],
      ),
    );
  }
}
