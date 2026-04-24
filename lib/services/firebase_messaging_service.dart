import 'package:firebase_messaging/firebase_messaging.dart';

import '../db/secure_db.dart';

class FirebaseMessagingService {
  FirebaseMessagingService(this._secureDb);

  final SecureDb _secureDb;

  Future<String?> initializeAndGetToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token != null && token.isNotEmpty) {
        await _secureDb.saveFcmToken(token);
      }
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSavedToken() {
    return _secureDb.loadFcmToken();
  }
}
