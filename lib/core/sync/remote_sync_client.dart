import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/app_config.dart';
import '../database/app_database.dart';
import '../database/sync_state.dart';
import '../network/client_header.dart';

class SyncItemResult {
  const SyncItemResult({
    required this.entityId,
    required this.outcome,
    this.serverPayloadJson,
  });

  final String entityId;
  final SyncOutcome outcome;
  final String? serverPayloadJson;
}

/// POST /sync/batch. Null means the request did not complete.
abstract class RemoteSyncClient {
  bool get isConfigured;

  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch);
}

class HttpRemoteSyncClient implements RemoteSyncClient {
  HttpRemoteSyncClient({this.endpoint = AppConfig.syncEndpoint});

  final String endpoint;

  @override
  bool get isConfigured => endpoint.isNotEmpty;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    if (!isConfigured || batch.isEmpty) {
      return null;
    }
    final Uri? uri = Uri.tryParse(endpoint);
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    final http.Client client = http.Client();
    try {
      final http.Response response = await client
          .post(
            uri,
            headers: const <String, String>{
              'content-type': 'application/json; charset=utf-8',
              ...ClientHeader.headers,
            },
            body: jsonEncode(<String, Object>{
              'operations': <Map<String, Object>>[
                for (final OutboxEntry row in batch)
                  <String, Object>{
                    'entityType': row.entityType,
                    'entityId': row.entityId,
                    'action': row.action,
                    'payload': jsonDecode(row.payloadJson),
                    'revision': row.revision,
                  },
              ],
            }),
          )
          .timeout(AppConfig.syncTimeout);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }
      return _parseResults(response.body);
    } on Object {
      return null;
    } finally {
      client.close();
    }
  }

  static List<SyncItemResult> _parseResults(String body) {
    final Object? decoded = jsonDecode(body);
    if (decoded is! Map) {
      return const <SyncItemResult>[];
    }
    final Object? results = decoded['results'];
    if (results is! List) {
      return const <SyncItemResult>[];
    }
    final List<SyncItemResult> parsed = <SyncItemResult>[];
    for (final Object? item in results) {
      if (item is! Map) {
        continue;
      }
      final Object? entityId = item['entityId'];
      final Object? outcomeName = item['outcome'];
      if (entityId is! String || outcomeName is! String) {
        continue;
      }
      final SyncOutcome? outcome = _outcome(outcomeName);
      if (outcome == null) {
        continue;
      }
      String? serverPayloadJson;
      final Object? serverPayload = item['serverPayload'];
      if (serverPayload != null) {
        serverPayloadJson = jsonEncode(serverPayload);
      }
      parsed.add(
        SyncItemResult(
          entityId: entityId,
          outcome: outcome,
          serverPayloadJson: serverPayloadJson,
        ),
      );
    }
    return parsed;
  }

  static SyncOutcome? _outcome(String name) {
    for (final SyncOutcome outcome in SyncOutcome.values) {
      if (outcome.name == name) {
        return outcome;
      }
    }
    return null;
  }
}
