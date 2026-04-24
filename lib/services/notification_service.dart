import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static const String _moodHistoryKey = 'mood_checkins_v1';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }

    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  Future<void> scheduleDailyMoodCheckins() async {
    if (kIsWeb) {
      return;
    }

    await _plugin.cancelAll();

    final now = tz.TZDateTime.now(tz.local);
    final schedule = <int, ({int hour, int minute, String label})>{
      2001: (hour: 9, minute: 0, label: 'Sabah check-in'),
      2002: (hour: 14, minute: 0, label: 'Ogle check-in'),
      2003: (hour: 20, minute: 0, label: 'Aksam check-in'),
    };

    for (final entry in schedule.entries) {
      var fireAt = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        entry.value.hour,
        entry.value.minute,
      );
      if (fireAt.isBefore(now)) {
        fireAt = fireAt.add(const Duration(days: 1));
      }

      await _plugin.zonedSchedule(
        entry.key,
        'Sakin Kal',
        '${entry.value.label}: kendini nasil hissediyorsun?',
        fireAt,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'mood_checkin_channel',
            'Mood Check-in',
            channelDescription: 'Gunluk mood check-in bildirimleri',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> scheduleMissedCheckinFollowUp({required String id}) async {
    if (kIsWeb) {
      return;
    }

    final fireAt = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 30));

    await _plugin.zonedSchedule(
      id.hashCode,
      'Sakin Kal - Check-in Hatirlatma',
      '30 dakika gecti. Mood check-in yaniti bekleniyor.',
      fireAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'checkin_followup_channel',
          'Check-in Follow Up',
          channelDescription: 'Cevapsiz check-in takip bildirimleri',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> triggerTrustedContactAlert(String? trustedContact) async {
    if (kIsWeb) {
      return;
    }

    final suffix = trustedContact == null || trustedContact.isEmpty
        ? 'Acil durum kisisi tanimli degil.'
        : 'Acil kisi: $trustedContact';

    await _plugin.show(
      9090,
      'Sakin Kal - Acil Uyari',
      'Kullanici check-in yaniti vermedi. $suffix',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'emergency_channel',
          'Emergency Alerts',
          channelDescription: 'Acil durum bildirimleri',
          importance: Importance.max,
          priority: Priority.max,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> loadMoodHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_moodHistoryKey);
    if (raw == null || raw.isEmpty) {
      return <Map<String, dynamic>>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> saveMoodHistory(List<Map<String, dynamic>> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_moodHistoryKey, jsonEncode(data));
  }
}
