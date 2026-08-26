import 'package:flutter_riverpod/flutter_riverpod.dart';

enum SyncState { idle, syncing, error }

class SyncStatusNotifier extends Notifier<SyncState> {
  @override
  SyncState build() => SyncState.idle;

  void setSyncing() => state = SyncState.syncing;
  void setIdle() => state = SyncState.idle;
  void setError() => state = SyncState.error;
}

final syncStatusProvider = NotifierProvider<SyncStatusNotifier, SyncState>(() => SyncStatusNotifier());
