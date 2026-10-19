import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../domain/pest_prediction.dart';
import 'pest_id_providers.dart';

/// Newest identifications first, one page at a time.
class HistoryController extends AsyncNotifier<List<PestHistoryEntry>> {
  static const int pageSize = 15;

  int _offset = 0;
  bool _hasMore = true;

  bool get hasMore => _hasMore;

  @override
  Future<List<PestHistoryEntry>> build() {
    return _fetch(reset: true);
  }

  Future<void> loadMore() async {
    if (!_hasMore) {
      return;
    }
    final List<PestHistoryEntry> current = state.value ?? <PestHistoryEntry>[];
    try {
      final List<PestHistoryEntry> next = await _fetch(reset: false);
      state = AsyncData<List<PestHistoryEntry>>(<PestHistoryEntry>[
        ...current,
        ...next,
      ]);
    } on AppException {
      state = AsyncData<List<PestHistoryEntry>>(current);
    }
  }

  Future<List<PestHistoryEntry>> _fetch({required bool reset}) async {
    if (reset) {
      _offset = 0;
      _hasMore = true;
    }
    final Result<List<PestHistoryEntry>> result = await ref
        .read(pestHistoryRepositoryProvider)
        .page(limit: pageSize, offset: _offset);
    final AppException? error = result.error;
    if (error != null) {
      throw error;
    }
    final List<PestHistoryEntry> page = result.value ?? <PestHistoryEntry>[];
    _offset += page.length;
    _hasMore = page.length == pageSize;
    return page;
  }
}
