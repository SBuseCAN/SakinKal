import 'background_task_service_stub.dart'
    if (dart.library.io) 'background_task_service_io.dart' as impl;

Future<void> initializeBackgroundTasks() {
  return impl.initializeBackgroundTasks();
}
