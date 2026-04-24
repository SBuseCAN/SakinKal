import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';

import 'db/secure_db.dart';
import 'router.dart';
import 'screens/consent_screen.dart';
import 'services/background_task_service.dart';
import 'services/biometric_service.dart';
import 'services/firebase_messaging_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Optional in local/dev builds.
    }

    try {
      await Firebase.initializeApp();
    } catch (_) {
      // Firebase is optional in this workspace until platform config is provided.
    }
  }

  final notificationService = NotificationService();
  await notificationService.initialize();
  await notificationService.scheduleDailyMoodCheckins();

  await initializeBackgroundTasks();

  runApp(const ProviderScope(child: SakinKalApp()));
}

class SakinKalApp extends StatelessWidget {
  const SakinKalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Sakin Kal',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A4D68),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      routerConfig: appRouter,
      builder: (context, child) {
        return AppBiometricGate(child: child ?? const SizedBox.shrink());
      },
    );
  }
}

class AppBiometricGate extends StatefulWidget {
  const AppBiometricGate({super.key, required this.child});

  final Widget child;

  @override
  State<AppBiometricGate> createState() => _AppBiometricGateState();
}

class _AppBiometricGateState extends State<AppBiometricGate> {
  final _secureDb = SecureDb();
  final _biometric = BiometricService();

  bool _isReady = false;
  bool _unlocked = false;
  bool _consentAccepted = false;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    if (kIsWeb) {
      final consentAccepted = await _secureDb.isConsentAccepted();
      if (!mounted) {
        return;
      }
      setState(() {
        _consentAccepted = consentAccepted;
        _unlocked = true;
        _isReady = true;
      });
      return;
    }

    final consentAccepted = await _secureDb.isConsentAccepted();
    if (!consentAccepted) {
      if (!mounted) {
        return;
      }
      setState(() {
        _consentAccepted = false;
        _unlocked = false;
        _isReady = true;
      });
      return;
    }

    final enabled = await _secureDb.isBiometricEnabled();

    try {
      final fcmService = FirebaseMessagingService(_secureDb);
      await fcmService.initializeAndGetToken();
    } catch (_) {
      // Device or platform may not support Firebase yet.
    }

    if (!enabled) {
      if (!mounted) {
        return;
      }
      setState(() {
        _consentAccepted = true;
        _unlocked = true;
        _isReady = true;
      });
      return;
    }

    final unlocked = await _biometric.authenticate();
    if (!mounted) {
      return;
    }
    setState(() {
      _consentAccepted = true;
      _unlocked = unlocked;
      _isReady = true;
    });
  }

  Future<void> _acceptConsent() async {
    await _secureDb.setConsentAccepted(true);
    await _check();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return const ColoredBox(
        color: Colors.white,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_consentAccepted) {
      return ConsentScreen(onAccepted: _acceptConsent);
    }

    if (!_unlocked) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Uygulama kilitli. Biyometri ile giris gerekli.'),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _check,
                  child: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return widget.child;
  }
}
