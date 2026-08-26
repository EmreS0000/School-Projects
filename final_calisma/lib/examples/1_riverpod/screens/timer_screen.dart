import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/timer_provider.dart';

/// ============================================
/// TIMER SCREEN - STREAMPROVIDER ÖRNEĞİ
/// ============================================

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StreamProvider - Timer'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Bilgi kartı
          Card(
            color: Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.stream, color: Colors.orange[700], size: 40),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'StreamProvider',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Sürekli güncellenen veri akışları için kullanılır',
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

          const SizedBox(height: 16),

          // 1. Basit Timer
          _buildTimerCard(ref),

          const SizedBox(height: 16),

          // 2. Hızlı Timer
          _buildFastTimerCard(ref),

          const SizedBox(height: 16),

          // 3. Dijital Saat
          _buildClockCard(ref),

          const SizedBox(height: 16),

          // 4. Stopwatch
          _buildStopwatchCard(ref),

          const SizedBox(height: 16),

          // 5. Mesaj Stream
          _buildMessageStreamCard(ref),
        ],
      ),
    );
  }

  Widget _buildTimerCard(WidgetRef ref) {
    final timerAsync = ref.watch(timerProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '⏱️ Basit Timer (1 saniye)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            timerAsync.when(
              data: (count) => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  count.toString(),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, s) => Text('Hata: $e'),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => ref.invalidate(timerProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Yeniden Başlat'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFastTimerCard(WidgetRef ref) {
    final fastTimerAsync = ref.watch(fastTimerProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '⚡ Hızlı Timer (500ms)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            fastTimerAsync.when(
              data: (count) => Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${count ~/ 2}s ${count % 2 * 500}ms',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ),
              loading: () => const CircularProgressIndicator(),
              error: (e, s) => Text('Hata: $e'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClockCard(WidgetRef ref) {
    final formattedTime = ref.watch(formattedClockProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '🕐 Dijital Saat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                formattedTime,
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.greenAccent,
                  fontFamily: 'monospace',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopwatchCard(WidgetRef ref) {
    final stopwatchAsync = ref.watch(stopwatchProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              '⏱️ Stopwatch',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            stopwatchAsync.when(
              data: (duration) {
                final minutes = duration.inMinutes.toString().padLeft(2, '0');
                final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
                final milliseconds = ((duration.inMilliseconds % 1000) ~/ 10)
                    .toString()
                    .padLeft(2, '0');

                return Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.purple[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '$minutes:$seconds.$milliseconds',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.purple,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (e, s) => Text('Hata: $e'),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton.icon(
                  onPressed: () => ref.invalidate(stopwatchProvider),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Sıfırla'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageStreamCard(WidgetRef ref) {
    final messageAsync = ref.watch(messageStreamProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '💬 Mesaj Stream (3 saniyede bir)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            messageAsync.when(
              data: (message) => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${message.timestamp.hour}:${message.timestamp.minute}:${message.timestamp.second}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              loading: () => Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 16),
                    Text('İlk mesaj bekleniyor...'),
                  ],
                ),
              ),
              error: (e, s) => Text('Hata: $e'),
            ),
          ],
        ),
      ),
    );
  }
}

/// ============================================
/// STREAM LISTENER ÖRNEĞİ
/// ============================================

class StreamListenerExample extends ConsumerStatefulWidget {
  const StreamListenerExample({super.key});

  @override
  ConsumerState<StreamListenerExample> createState() =>
      _StreamListenerExampleState();
}

class _StreamListenerExampleState extends ConsumerState<StreamListenerExample> {
  int _notificationCount = 0;

  @override
  Widget build(BuildContext context) {
    // Stream'i dinle ve her güncelleme olduğunda callback çalıştır
    ref.listen<AsyncValue<int>>(timerProvider, (previous, next) {
      next.whenData((count) {
        if (count > 0 && count % 5 == 0) {
          setState(() => _notificationCount++);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('5 saniye geçti! (Toplam: $count)'),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Stream Listener'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Bildirim Sayısı: $_notificationCount',
              style: const TextStyle(fontSize: 24),
            ),
            const SizedBox(height: 16),
            const Text('Her 5 saniyede bir bildirim gelecek'),
          ],
        ),
      ),
    );
  }
}
