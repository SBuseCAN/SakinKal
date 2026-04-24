import 'package:workmanager/workmanager.dart';

import 'notification_service.dart';

const String kMoodCheckinTask = 'mood_checkin_task';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == kMoodCheckinTask) {
      final notificationService = NotificationService();
      await notificationService.initialize();
      await notificationService.scheduleDailyMoodCheckins();
    }
    return Future.value(true);
  });
}

Future<void> initializeBackgroundTasks() async {
  await Workmanager().initialize(callbackDispatcher);
  await Workmanager().registerPeriodicTask(
    'mood-checkin-periodic-id',
    kMoodCheckinTask,
    frequency: const Duration(hours: 8),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
  );
}
