import 'dart:convert';

import 'package:http/http.dart' as http;

/// One public video from the Ministry of Agriculture Ethiopia channel.
class ChannelVideo {
  const ChannelVideo({
    required this.id,
    required this.title,
    this.published = '',
    this.duration = '',
    this.thumbnailUrl = '',
  });

  final String id;
  final String title;
  final String published;
  final String duration;
  final String thumbnailUrl;
}

/// One page of channel videos. [continuation] loads the following page.
class YoutubePage {
  const YoutubePage({required this.videos, this.continuation});

  final List<ChannelVideo> videos;
  final String? continuation;
}

/// Reads the public videos tab one page at a time.
abstract class YoutubeCatalog {
  Future<YoutubePage> page({String? continuation, String languageCode = 'en'});
}

class YoutubeCatalogException implements Exception {
  const YoutubeCatalogException();
}

/// YouTube's public videos tab for https://www.youtube.com/@MoA-Ethiopia/videos.
///
/// Each call returns one page. The next page is requested only when the user
/// asks for it, using the continuation token from the previous page.
class YoutubeChannelClient implements YoutubeCatalog {
  YoutubeChannelClient({http.Client? client})
    : _client = client ?? http.Client();

  /// Channel opened by `@MoA-Ethiopia`.
  static const String channelBrowseId = 'UCeyz2jqWI_oocfizFj7BXrw';

  /// Videos tab, newest first, matching the channel videos link.
  static const String videosTabParams = 'EgZ2aWRlb3PyBgQKAjoA';

  /// Key published in YouTube's own website client. It only reads public data.
  static const String _webClientKey = 'AIzaSyAO_FJ2SlqU8Q4STEHLGCilw_Y9_11qcW8';
  static const String _webClientVersion = '2.20261016.01.00';

  final http.Client _client;

  @override
  Future<YoutubePage> page({
    String? continuation,
    String languageCode = 'en',
  }) async {
    final Map<String, Object?> body = <String, Object?>{
      'context': <String, Object?>{
        'client': <String, Object?>{
          'clientName': 'WEB',
          'clientVersion': _webClientVersion,
          'hl': languageCode,
        },
      },
      if (continuation == null) 'browseId': channelBrowseId,
      if (continuation == null) 'params': videosTabParams,
      'continuation': ?continuation,
    };
    final http.Response response = await _client
        .post(
          Uri.parse(
            'https://www.youtube.com/youtubei/v1/browse?prettyPrint=false&key=$_webClientKey',
          ),
          headers: const <String, String>{
            'Content-Type': 'application/json',
            'User-Agent': 'Mozilla/5.0',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw const YoutubeCatalogException();
    }
    final YoutubePage parsed = parseYoutubeBrowse(jsonDecode(response.body));
    if (parsed.videos.isEmpty && continuation == null) {
      throw const YoutubeCatalogException();
    }
    return parsed;
  }

  void close() => _client.close();
}

/// Pulls video rows and the next-page token out of a YouTube browse payload.
YoutubePage parseYoutubeBrowse(Object? json) {
  final List<ChannelVideo> videos = <ChannelVideo>[];
  final Set<String> seen = <String>{};
  String? continuation;

  void walk(Object? node) {
    final Map<String, Object?>? map = _asMap(node);
    if (map != null) {
      for (final Object? value in map.values) {
        walk(value);
      }
      return;
    }
    if (node is! List) {
      return;
    }
    bool foundVideo = false;
    String? token;
    for (final Object? entry in node) {
      final Map<String, Object?>? item = _asMap(entry);
      if (item != null) {
        final ChannelVideo? video = _videoFromItem(item);
        if (video != null && seen.add(video.id)) {
          videos.add(video);
          foundVideo = true;
        }
        token = _continuationFromItem(item) ?? token;
      }
      walk(entry);
    }
    if (foundVideo && token != null) {
      continuation = token;
    }
  }

  walk(json);
  return YoutubePage(videos: videos, continuation: continuation);
}

Map<String, Object?>? _asMap(Object? value) {
  if (value is Map) {
    return value.map(
      (Object? key, Object? item) =>
          MapEntry<String, Object?>(key.toString(), item),
    );
  }
  return null;
}

ChannelVideo? _videoFromItem(Map<String, Object?> item) {
  final Map<String, Object?>? rich = _asMap(item['richItemRenderer']);
  final Map<String, Object?>? content = _asMap(rich?['content']);
  final Map<String, Object?>? lockup = _asMap(content?['lockupViewModel']);
  if (lockup == null || lockup['contentType'] != 'LOCKUP_CONTENT_TYPE_VIDEO') {
    return null;
  }
  final Object? id = lockup['contentId'];
  if (id is! String || id.length != 11) {
    return null;
  }
  final Map<String, Object?>? metadata = _asMap(
    _asMap(lockup['metadata'])?['lockupMetadataViewModel'],
  );
  final Object? title = _asMap(metadata?['title'])?['content'];
  if (title is! String || title.trim().isEmpty) {
    return null;
  }
  final List<String> parts = _metadataParts(metadata);
  return ChannelVideo(
    id: id,
    title: title.trim(),
    published: parts.length > 1 ? parts[1] : '',
    duration: _duration(lockup),
    thumbnailUrl: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
  );
}

List<String> _metadataParts(Map<String, Object?>? metadata) {
  final Object? rows = _asMap(
    _asMap(metadata?['metadata'])?['contentMetadataViewModel'],
  )?['metadataRows'];
  if (rows is! List || rows.isEmpty) {
    return const <String>[];
  }
  final Object? parts = _asMap(rows.first)?['metadataParts'];
  if (parts is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? part in parts)
      if (_asMap(_asMap(part)?['text'])?['content'] is String)
        (_asMap(_asMap(part)?['text'])?['content']! as String).trim(),
  ].where((String part) => part.isNotEmpty).toList();
}

String _duration(Map<String, Object?> lockup) {
  final Object? overlays = _asMap(
    _asMap(lockup['contentImage'])?['thumbnailViewModel'],
  )?['overlays'];
  if (overlays is! List) {
    return '';
  }
  for (final Object? overlay in overlays) {
    final Object? badges = _asMap(
      _asMap(overlay)?['thumbnailBottomOverlayViewModel'],
    )?['badges'];
    if (badges is! List) {
      continue;
    }
    for (final Object? badge in badges) {
      final Object? text = _asMap(
        _asMap(badge)?['thumbnailBadgeViewModel'],
      )?['text'];
      if (text is String && text.trim().isNotEmpty) {
        return text.trim();
      }
    }
  }
  return '';
}

String? _continuationFromItem(Map<String, Object?> item) {
  final Object? token = _asMap(
    _asMap(
      _asMap(item['continuationItemRenderer'])?['continuationEndpoint'],
    )?['continuationCommand'],
  )?['token'];
  if (token is String && token.isNotEmpty) {
    return token;
  }
  return null;
}
