/// States from the shared offline write flow. One set for every entity.
enum RecordSyncState {
  savedOnDevice,
  awaitingSync,
  syncing,
  syncedValidated,
  needsCorrection,
  conflictNeedsReview,
}

enum SyncAction { upsert, delete }

enum SyncOutcome { accepted, rejected, conflict }

enum ConflictChoice { keepMine, keepServer, merge }
