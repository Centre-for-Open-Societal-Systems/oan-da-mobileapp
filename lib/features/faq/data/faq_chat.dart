import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/sync/connectivity_port.dart';
import '../../auth/application/auth_providers.dart';

/// Loads a FAQ answer from chat and keeps it on the phone.
class FaqChat {
  FaqChat({
    required this.api,
    required this.database,
    required this.connectivity,
  });

  final ApiClient api;
  final AppDatabase database;
  final ConnectivityPort connectivity;

  Future<String> load({
    required String articleId,
    required String question,
    required String languageCode,
    required String offlineText,
  }) async {
    final String key = 'faq_answer_${articleId}_$languageCode';
    final String? saved = await database.readSetting(key);
    if (!await connectivity.isOnline) {
      return _kept(saved, offlineText);
    }
    final ApiResult result = await api.post(
      ApiEndpoints.faqChat,
      body: <String, String>{
        'message': question,
        'language': languageCode,
      },
    );
    final String? text = result.ok ? _answer(result.json, result.body) : null;
    if (text != null && text.isNotEmpty) {
      await database.writeSetting(key, text);
      return text;
    }
    return _kept(saved, offlineText);
  }

  String _kept(String? saved, String offlineText) {
    if (saved != null && saved.trim().isNotEmpty) {
      return saved;
    }
    return offlineText;
  }

  String? _answer(Map<String, Object?>? json, String body) {
    if (json != null) {
      for (final String key in <String>[
        'answer',
        'response',
        'reply',
        'content',
        'text',
        'message',
      ]) {
        final Object? value = json[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
      final Object? nested = json['data'] ?? json['result'];
      if (nested is Map) {
        return _answer(<String, Object?>{
          for (final MapEntry<Object?, Object?> entry in nested.entries)
            entry.key.toString(): entry.value,
        }, '');
      }
    }
    final String plain = body.trim();
    if (plain.isNotEmpty && !plain.startsWith('{') && !plain.startsWith('<')) {
      return plain;
    }
    return null;
  }
}

final faqChatProvider = Provider<FaqChat>((Ref ref) {
  return FaqChat(
    api: ref.watch(apiClientProvider),
    database: ref.watch(appDatabaseProvider),
    connectivity: ref.watch(connectivityPortProvider),
  );
});
