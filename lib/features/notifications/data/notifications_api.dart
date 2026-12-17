import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'notification_catalog.dart';

/// Gateway calls for the farmer notification inbox.
class NotificationsApi {
  const NotificationsApi(this.client);

  final ApiClient client;

  Future<ApiResult> list({
    String readStatus = 'all',
    int limit = 20,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.notifications,
      query: <String, String>{
        'read_status': readStatus,
        'limit': '$limit',
        'start': '$start',
      },
    );
  }

  Future<ApiResult> markRead(List<String> notificationIds) {
    return client.patch(
      ApiEndpoints.markNotificationsRead,
      body: <String, Object>{'notification_ids': notificationIds},
    );
  }

  Future<ApiResult> deleteAll() {
    return client.delete(ApiEndpoints.notifications);
  }
}

/// Reads the list payload. Unknown rows are skipped.
List<FarmerNotice> noticesFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return const <FarmerNotice>[];
  }
  final Object? data = json['data'];
  if (data is! Map) {
    return const <FarmerNotice>[];
  }
  final Object? rows = data['notifications'];
  if (rows is! List) {
    return const <FarmerNotice>[];
  }
  final List<FarmerNotice> notices = <FarmerNotice>[];
  for (final Object? row in rows) {
    final FarmerNotice? notice = _notice(row);
    if (notice != null) {
      notices.add(notice);
    }
  }
  return notices;
}

FarmerNotice? _notice(Object? row) {
  if (row is! Map) {
    return null;
  }
  final String id = _text(row['id']);
  final String title = _text(row['subject']);
  if (id.isEmpty || title.isEmpty) {
    return null;
  }
  final String message = _text(row['email_content']);
  return FarmerNotice(
    id: id,
    kind: noticeKindFor('$title $message'),
    title: title,
    message: message,
    read: _isRead(row['read']),
    createdAt: _text(row['creation']),
  );
}

String _text(Object? value) {
  if (value is String) {
    return value.trim();
  }
  return '';
}

bool _isRead(Object? value) {
  if (value is bool) {
    return value;
  }
  if (value is num) {
    return value != 0;
  }
  if (value is String) {
    final String text = value.trim().toLowerCase();
    return text == '1' || text == 'true';
  }
  return false;
}

NoticeKind noticeKindFor(String text) {
  final String haystack = text.toLowerCase();
  if (haystack.contains('loan') || haystack.contains('credit')) {
    return NoticeKind.credit;
  }
  if (haystack.contains('rain') || haystack.contains('weather')) {
    return NoticeKind.weather;
  }
  if (haystack.contains('price') || haystack.contains('market')) {
    return NoticeKind.market;
  }
  if (haystack.contains('consent')) {
    return NoticeKind.consents;
  }
  return NoticeKind.system;
}
