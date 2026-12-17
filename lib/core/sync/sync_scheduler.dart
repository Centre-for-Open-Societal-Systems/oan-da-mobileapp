/// Enqueues the background batch. Tests use an inline scheduler.
abstract class SyncScheduler {
  Future<void> enqueue();
}
