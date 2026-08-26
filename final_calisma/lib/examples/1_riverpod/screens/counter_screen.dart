import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/counter_provider.dart';

/// ============================================
/// COUNTER SCREEN - STATEPROVIDER ÖRNEĞİ
/// ============================================

class CounterScreen extends ConsumerWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch() - State değiştiğinde widget yeniden build olur
    final count = ref.watch(counterProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('StateProvider - Counter'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Bilgi kartı
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Icon(Icons.info_outline, size: 40, color: Colors.blue),
                    const SizedBox(height: 8),
                    const Text(
                      'StateProvider',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Basit state yönetimi için kullanılır.\n'
                      'Primitive tipler: int, String, bool',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Counter değeri
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 72,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),

            const SizedBox(height: 48),

            // Butonlar
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Azalt butonu
                FloatingActionButton(
                  heroTag: 'decrease',
                  onPressed: () {
                    // ref.read() - Sadece değeri güncelle, UI yeniden build edilmez
                    ref.read(counterProvider.notifier).state--;
                  },
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.remove),
                ),

                const SizedBox(width: 16),

                // Sıfırla butonu
                FloatingActionButton.extended(
                  heroTag: 'reset',
                  onPressed: () {
                    ref.read(counterProvider.notifier).state = 0;
                  },
                  backgroundColor: Colors.grey,
                  label: const Text('SIFIRLA'),
                  icon: const Icon(Icons.refresh),
                ),

                const SizedBox(width: 16),

                // Artır butonu
                FloatingActionButton(
                  heroTag: 'increase',
                  onPressed: () {
                    ref.read(counterProvider.notifier).state++;
                  },
                  backgroundColor: Colors.green,
                  child: const Icon(Icons.add),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Hızlı aksiyonlar
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () {
                    ref.read(counterProvider.notifier).state += 10;
                  },
                  child: const Text('+10'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(counterProvider.notifier).state -= 10;
                  },
                  child: const Text('-10'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.read(counterProvider.notifier).state *= 2;
                  },
                  child: const Text('×2'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (count != 0) {
                      ref.read(counterProvider.notifier).state ~/= 2;
                    }
                  },
                  child: const Text('÷2'),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Durum bilgisi
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  _buildInfoRow('Değer', count.toString()),
                  _buildInfoRow('Çift mi?', count % 2 == 0 ? 'Evet ✅' : 'Hayır ❌'),
                  _buildInfoRow('Pozitif mi?', count > 0 ? 'Evet ✅' : 'Hayır ❌'),
                  _buildInfoRow(
                    'Kategori',
                    count == 0
                        ? 'Sıfır'
                        : count > 0
                            ? 'Pozitif'
                            : 'Negatif',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            value,
            style: const TextStyle(color: Colors.blue),
          ),
        ],
      ),
    );
  }
}

/// ============================================
/// CONSUMER WIDGET vs STATEFULWIDGET
/// ============================================

/// ConsumerWidget kullanımı (Önerilen)
/// - Otomatik ref erişimi
/// - Daha az boilerplate
/// - Riverpod best practice

/// StatefulWidget ile kullanım (Alternatif)
class CounterScreenStateful extends StatefulWidget {
  const CounterScreenStateful({super.key});

  @override
  State<CounterScreenStateful> createState() => _CounterScreenStatefulState();
}

class _CounterScreenStatefulState extends State<CounterScreenStateful> {
  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final count = ref.watch(counterProvider);
        
        return Scaffold(
          appBar: AppBar(title: const Text('StatefulWidget + Consumer')),
          body: Center(
            child: Text('Count: $count'),
          ),
        );
      },
    );
  }
}
