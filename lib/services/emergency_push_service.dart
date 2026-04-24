import 'dart:convert';

import 'package:http/http.dart' as http;

class EmergencyPushService {
  Future<bool> sendMissedCheckinAlert({
    required Uri endpoint,
    required String? trustedContact,
    required String? trustedContactToken,
    required String? requesterToken,
    required String checkinId,
    required String occurredAtIso,
  }) async {
    final body = {
      'type': 'MISSED_CHECKIN',
      'checkinId': checkinId,
      'occurredAtIso': occurredAtIso,
      'trustedContact': trustedContact,
      'trustedContactToken': trustedContactToken,
      'requesterToken': requesterToken,
    };

    try {
      final response = await http.post(
        endpoint,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }
}
