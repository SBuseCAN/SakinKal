import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/panic_event.dart';

class LocalHistoryService {
  static const String _panicHistoryKey = 'panic_history_v1';

  Future<List<PanicEvent>> loadPanicHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_panicHistoryKey);
    if (raw == null || raw.isEmpty) {
      return <PanicEvent>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => PanicEvent.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> savePanicHistory(List<PanicEvent> events) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(events.map((e) => e.toMap()).toList());
    await prefs.setString(_panicHistoryKey, payload);
  }
}