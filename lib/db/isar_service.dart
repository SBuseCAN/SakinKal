import '../models/panic_event.dart';
import '../services/local_history_service.dart';

class IsarService {
  IsarService(this._localHistoryService);

  final LocalHistoryService _localHistoryService;

  Future<List<PanicEvent>> loadCrisisHistory() {
    return _localHistoryService.loadPanicHistory();
  }

  Future<void> saveCrisisHistory(List<PanicEvent> events) {
    return _localHistoryService.savePanicHistory(events);
  }
}
