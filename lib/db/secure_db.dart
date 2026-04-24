import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureDb {
  static const _trustedContactKey = 'trusted_contact_v1';
  static const _biometricEnabledKey = 'biometric_enabled_v1';
  static const _consentAcceptedKey = 'consent_accepted_v1';
  static const _fcmTokenKey = 'fcm_token_v1';
  static const _trustedContactTokenKey = 'trusted_contact_token_v1';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<void> saveTrustedContact(String contact) async {
    await _storage.write(key: _trustedContactKey, value: contact.trim());
  }

  Future<String?> loadTrustedContact() async {
    final value = await _storage.read(key: _trustedContactKey);
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return value;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(
      key: _biometricEnabledKey,
      value: jsonEncode({'enabled': enabled}),
    );
  }

  Future<bool> isBiometricEnabled() async {
    final raw = await _storage.read(key: _biometricEnabledKey);
    if (raw == null) {
      return false;
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map['enabled'] as bool? ?? false;
  }

  Future<void> setConsentAccepted(bool accepted) async {
    await _storage.write(
      key: _consentAcceptedKey,
      value: jsonEncode({'accepted': accepted}),
    );
  }

  Future<bool> isConsentAccepted() async {
    final raw = await _storage.read(key: _consentAcceptedKey);
    if (raw == null) {
      return false;
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map['accepted'] as bool? ?? false;
  }

  Future<void> saveFcmToken(String token) async {
    await _storage.write(key: _fcmTokenKey, value: token);
  }

  Future<String?> loadFcmToken() async {
    final token = await _storage.read(key: _fcmTokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return token;
  }

  Future<void> saveTrustedContactToken(String token) async {
    await _storage.write(key: _trustedContactTokenKey, value: token.trim());
  }

  Future<String?> loadTrustedContactToken() async {
    final token = await _storage.read(key: _trustedContactTokenKey);
    if (token == null || token.trim().isEmpty) {
      return null;
    }
    return token;
  }
}
