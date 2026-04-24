import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../db/secure_db.dart';
import '../models/mood_entry.dart';
import '../services/emergency_push_service.dart';
import '../services/notification_service.dart';
import '../services/sync_queue.dart';

class MoodState {
  const MoodState({
    this.entries = const <MoodEntry>[],
    this.isBusy = false,
  });

  final List<MoodEntry> entries;
  final bool isBusy;

  MoodState copyWith({
    List<MoodEntry>? entries,
    bool? isBusy,
  }) {
    return MoodState(
      entries: entries ?? this.entries,
      isBusy: isBusy ?? this.isBusy,
    );
  }
}

class MoodNotifier extends StateNotifier<MoodState> {
  MoodNotifier(
    this._notificationService,
    this._syncQueue,
    this._secureDb,
    this._pushService,
  )
      : super(const MoodState()) {
    load();
  }

  final NotificationService _notificationService;
  final SyncQueueService _syncQueue;
  final SecureDb _secureDb;
  final EmergencyPushService _pushService;

  Future<void> load() async {
    final data = await _notificationService.loadMoodHistory();
    final entries = data.map(MoodEntry.fromMap).toList();
    state = state.copyWith(entries: entries);

    for (final entry in entries) {
      if (entry.score == null && !entry.missed) {
        final scheduledAt = DateTime.tryParse(entry.scheduledIso);
        if (scheduledAt != null &&
            DateTime.now().difference(scheduledAt) > const Duration(minutes: 30)) {
          final trustedContact = await _secureDb.loadTrustedContact();
          final trustedContactToken = await _secureDb.loadTrustedContactToken();
          await markMissedAndAlert(
            id: entry.id,
            trustedContact: trustedContact,
            trustedContactToken: trustedContactToken,
          );
        }
      }
    }
  }

  Future<void> createCheckin() async {
    final item = MoodEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      scheduledIso: DateTime.now().toIso8601String(),
    );

    final updated = <MoodEntry>[item, ...state.entries].take(100).toList();
    state = state.copyWith(entries: updated);
    await _notificationService
        .saveMoodHistory(updated.map((e) => e.toMap()).toList());
    await _notificationService.scheduleMissedCheckinFollowUp(id: item.id);

    Future<void>.delayed(const Duration(minutes: 30), () async {
      MoodEntry? current;
      for (final entry in state.entries) {
        if (entry.id == item.id) {
          current = entry;
          break;
        }
      }
      if (current == null || current.score != null || current.missed) {
        return;
      }

      final trustedContact = await _secureDb.loadTrustedContact();
      final trustedContactToken = await _secureDb.loadTrustedContactToken();
      await markMissedAndAlert(
        id: item.id,
        trustedContact: trustedContact,
        trustedContactToken: trustedContactToken,
      );
    });
  }

  Future<void> answerCheckin(String id, int score) async {
    final updated = state.entries.map((entry) {
      if (entry.id != id) {
        return entry;
      }
      return entry.copyWith(
        score: score,
        respondedIso: DateTime.now().toIso8601String(),
        missed: false,
      );
    }).toList();

    state = state.copyWith(entries: updated);
    await _notificationService
        .saveMoodHistory(updated.map((e) => e.toMap()).toList());

    await _syncQueue.enqueue({
      'type': 'mood_answer',
      'id': id,
      'score': score,
      'at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> markMissedAndAlert({
    required String id,
    required String? trustedContact,
    required String? trustedContactToken,
  }) async {
    final updated = state.entries.map((entry) {
      if (entry.id != id || entry.score != null) {
        return entry;
      }
      return entry.copyWith(missed: true);
    }).toList();

    state = state.copyWith(entries: updated);
    await _notificationService
        .saveMoodHistory(updated.map((e) => e.toMap()).toList());
    await _notificationService.triggerTrustedContactAlert(trustedContact);

    final endpoint = dotenv.isInitialized ? dotenv.env['EMERGENCY_PUSH_ENDPOINT'] : null;
    if (endpoint == null || endpoint.isEmpty) {
      return;
    }

    final requesterToken = await _secureDb.loadFcmToken();
    await _pushService.sendMissedCheckinAlert(
      endpoint: Uri.parse(endpoint),
      trustedContact: trustedContact,
      trustedContactToken: trustedContactToken,
      requesterToken: requesterToken,
      checkinId: id,
      occurredAtIso: DateTime.now().toIso8601String(),
    );
  }

  Future<void> flushQueue() async {
    await _syncQueue.flush();
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final syncQueueProvider = Provider<SyncQueueService>((ref) {
  return SyncQueueService();
});

final secureDbProvider = Provider<SecureDb>((ref) {
  return SecureDb();
});

final emergencyPushServiceProvider = Provider<EmergencyPushService>((ref) {
  return EmergencyPushService();
});

final moodProvider = StateNotifierProvider<MoodNotifier, MoodState>((ref) {
  return MoodNotifier(
    ref.watch(notificationServiceProvider),
    ref.watch(syncQueueProvider),
    ref.watch(secureDbProvider),
    ref.watch(emergencyPushServiceProvider),
  );
});
