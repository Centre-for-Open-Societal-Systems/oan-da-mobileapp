/// Whether another registry page should be requested.
///
/// A short page means the list is finished. An explicit [total] stops the
/// loop once every row is in hand. A full page with no total keeps going.
bool shouldFetchNextPage({
  required int pageLength,
  required int pageSize,
  required int loaded,
  int total = 0,
}) {
  if (pageLength <= 0 || pageSize <= 0) {
    return false;
  }
  if (total > 0 && loaded >= total) {
    return false;
  }
  if (pageLength < pageSize) {
    return false;
  }
  return true;
}

/// Explicit list total from common registry metadata. Zero means unknown.
int listTotalFromMeta(Map<String, Object?>? json) {
  final Object? meta = json?['meta'];
  if (meta is Map) {
    final int total = _asInt(meta['total']);
    if (total > 0) {
      return total;
    }
    final int items = _asInt(meta['number_of_items']);
    if (items > 0) {
      return items;
    }
  }
  final Object? data = json?['data'];
  if (data is Map) {
    final int total = _asInt(data['total']);
    if (total > 0) {
      return total;
    }
    final Object? pagination = data['pagination'];
    if (pagination is Map) {
      final int count = _asInt(pagination['total_count']);
      if (count > 0) {
        return count;
      }
    }
  }
  return 0;
}

int _asInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  if (value is String) {
    return int.tryParse(value.trim()) ?? 0;
  }
  return 0;
}
