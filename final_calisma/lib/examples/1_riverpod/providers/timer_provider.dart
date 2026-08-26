import 'package:flutter_riverpod/flutter_riverpod.dart';

/// ============================================
/// STREAMPROVIDER - SÜREKLI VERİ AKIŞI
/// ============================================
/// 
/// StreamProvider, sürekli güncellenen veriler için kullanılır.
/// Gerçek zamanlı veri akışları için idealdir.
/// 
/// KULLANIM ALANLARI:
/// - Gerçek zamanlı chat
/// - Canlı konum takibi
/// - WebSocket bağlantıları
/// - Firebase Firestore streams
/// - Timer/Stopwatch

/// ============================================
/// TIMER STREAM
/// ============================================

/// Her saniye güncellenen sayaç
final timerProvider = StreamProvider<int>((ref) {
  return Stream.periodic(
    const Duration(seconds: 1),
    (count) => count,
  );
});

/// Her 500ms güncellenen hızlı sayaç
final fastTimerProvider = StreamProvider<int>((ref) {
  return Stream.periodic(
    const Duration(milliseconds: 500),
    (count) => count,
  );
});

/// ============================================
/// STOPWATCH STREAM
/// ============================================

class StopwatchService {
  Stream<Duration> startStopwatch() async* {
    final stopwatch = Stopwatch()..start();
    
    while (true) {
      await Future.delayed(const Duration(milliseconds: 100));
      yield stopwatch.elapsed;
    }
  }
}

final stopwatchServiceProvider = Provider((ref) => StopwatchService());

final stopwatchProvider = StreamProvider<Duration>((ref) {
  final service = ref.read(stopwatchServiceProvider);
  return service.startStopwatch();
});

/// ============================================
/// MESAJ STREAM (Chat simülasyonu)
/// ============================================

class MessageModel {
  final String id;
  final String text;
  final DateTime timestamp;

  MessageModel({
    required this.id,
    required this.text,
    required this.timestamp,
  });
}

class ChatService {
  Stream<MessageModel> messageStream() async* {
    final messages = [
      'Merhaba! 👋',
      'Riverpod StreamProvider çalışıyor',
      'Gerçek zamanlı veri akışı',
      'Her 3 saniyede bir mesaj',
      'Harika değil mi? 🚀',
    ];

    int index = 0;
    
    while (true) {
      await Future.delayed(const Duration(seconds: 3));
      
      yield MessageModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: messages[index % messages.length],
        timestamp: DateTime.now(),
      );
      
      index++;
    }
  }
}

final chatServiceProvider = Provider((ref) => ChatService());

final messageStreamProvider = StreamProvider<MessageModel>((ref) {
  final service = ref.read(chatServiceProvider);
  return service.messageStream();
});

/// ============================================
/// MESAJ GEÇMİŞİ (Accumulator pattern)
/// ============================================

final messageHistoryProvider = StreamProvider<List<MessageModel>>((ref) {
  final messages = <MessageModel>[];
  
  return ref.watch(messageStreamProvider.stream).map((messageAsync) {
    return messageAsync.when(
      data: (message) {
        messages.add(message);
        // Son 10 mesajı tut
        if (messages.length > 10) {
          messages.removeAt(0);
        }
        return List<MessageModel>.from(messages);
      },
      loading: () => messages,
      error: (_, __) => messages,
    );
  });
});

/// ============================================
/// GERÇEK ZAMANLI SAAT
/// ============================================

final clockProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(
    const Duration(seconds: 1),
    (_) => DateTime.now(),
  );
});

/// Formatlanmış saat
final formattedClockProvider = Provider<String>((ref) {
  final clockAsync = ref.watch(clockProvider);
  
  return clockAsync.when(
    data: (dateTime) {
      final hour = dateTime.hour.toString().padLeft(2, '0');
      final minute = dateTime.minute.toString().padLeft(2, '0');
      final second = dateTime.second.toString().padLeft(2, '0');
      return '$hour:$minute:$second';
    },
    loading: () => '--:--:--',
    error: (_, __) => 'ERROR',
  );
});

/// ============================================
/// KULLANIM ÖRNEKLERİ
/// ============================================

/// 1. STREAMPROVIDER OKUMA
/// ```dart
/// class TimerWidget extends ConsumerWidget {
///   @override
///   Widget build(BuildContext context, WidgetRef ref) {
///     final timerAsync = ref.watch(timerProvider);
///     
///     return timerAsync.when(
///       data: (count) => Text('Saniye: $count'),
///       loading: () => CircularProgressIndicator(),
///       error: (error, stack) => Text('Error: $error'),
///     );
///   }
/// }
/// ```

/// 2. STREAM DİNLEME
/// ```dart
/// ref.listen<AsyncValue<int>>(timerProvider, (previous, next) {
///   next.whenData((count) {
///     if (count % 10 == 0) {
///       print('10 saniye geçti!');
///     }
///   });
/// });
/// ```

/// 3. MANUEL KONTROLS
/// ```dart
/// // Yeniden başlat
/// ref.refresh(timerProvider);
/// 
/// // Dispose et
/// ref.invalidate(timerProvider);
/// ```
