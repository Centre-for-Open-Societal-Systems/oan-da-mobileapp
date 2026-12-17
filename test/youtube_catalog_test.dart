import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:open_agri_net/features/library/data/youtube_catalog.dart';

void main() {
  test(
    'browse payload keeps the video page token and ignores other tokens',
    () {
      final YoutubePage page = parseYoutubeBrowse(jsonDecode(_firstPage));

      expect(page.videos, hasLength(1));
      expect(page.videos.single.id, 'ZYKvQ-fklH4');
      expect(page.videos.single.title, 'Teff video');
      expect(page.videos.single.duration, '6:17');
      expect(page.videos.single.published, '3d ago');
      expect(
        page.videos.single.thumbnailUrl,
        'https://i.ytimg.com/vi/ZYKvQ-fklH4/hqdefault.jpg',
      );
      expect(page.continuation, 'NEXT');
    },
  );

  test('continuation payload appends the next page only', () {
    final YoutubePage page = parseYoutubeBrowse(jsonDecode(_nextPage));

    expect(page.videos.single.title, 'Second video');
    expect(page.continuation, isNull);
  });

  test('client asks for the channel first, then the continuation', () async {
    final List<String?> continuations = <String?>[];
    final YoutubeChannelClient client = YoutubeChannelClient(
      client: MockClient((http.Request request) async {
        final Map<String, Object?> body =
            jsonDecode(request.body) as Map<String, Object?>;
        continuations.add(body['continuation'] as String?);
        final Map<String, Object?> context =
            body['context']! as Map<String, Object?>;
        final Map<String, Object?> clientContext =
            context['client']! as Map<String, Object?>;
        expect(clientContext.containsKey('gl'), isFalse);
        if (body['continuation'] == null) {
          expect(body['browseId'], YoutubeChannelClient.channelBrowseId);
          expect(body['params'], YoutubeChannelClient.videosTabParams);
          return http.Response(_firstPage, 200);
        }
        return http.Response(_nextPage, 200);
      }),
    );

    final YoutubePage first = await client.page();
    final YoutubePage second = await client.page(
      continuation: first.continuation,
    );

    expect(continuations, <String?>[null, 'NEXT']);
    expect(first.videos.single.title, 'Teff video');
    expect(second.videos.single.title, 'Second video');
    client.close();
  });
}

const String _video = '''
{
  "richItemRenderer": {
    "content": {
      "lockupViewModel": {
        "contentId": "ZYKvQ-fklH4",
        "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
        "metadata": {
          "lockupMetadataViewModel": {
            "title": {"content": "Teff video"},
            "metadata": {
              "contentMetadataViewModel": {
                "metadataRows": [
                  {
                    "metadataParts": [
                      {"text": {"content": "144"}},
                      {"text": {"content": "3d ago"}}
                    ]
                  }
                ]
              }
            }
          }
        },
        "contentImage": {
          "thumbnailViewModel": {
            "overlays": [
              {
                "thumbnailBottomOverlayViewModel": {
                  "badges": [
                    {"thumbnailBadgeViewModel": {"text": "6:17"}}
                  ]
                }
              }
            ]
          }
        }
      }
    }
  }
}
''';

final String _firstPage =
    '''
{
  "contents": {
    "twoColumnBrowseResultsRenderer": {
      "tabs": [
        {},
        {
          "tabRenderer": {
            "content": {
              "richGridRenderer": {
                "contents": [
                  $_video,
                  {
                    "continuationItemRenderer": {
                      "continuationEndpoint": {
                        "continuationCommand": {"token": "NEXT"}
                      }
                    }
                  }
                ]
              }
            }
          }
        }
      ]
    }
  },
  "other": [
    {
      "continuationItemRenderer": {
        "continuationEndpoint": {
          "continuationCommand": {"token": "WRONG"}
        }
      }
    }
  ]
}
''';

const String _nextPage = '''
{
  "onResponseReceivedActions": [
    {
      "appendContinuationItemsAction": {
        "continuationItems": [
          {
            "richItemRenderer": {
              "content": {
                "lockupViewModel": {
                  "contentId": "jeclAeZMeOM",
                  "contentType": "LOCKUP_CONTENT_TYPE_VIDEO",
                  "metadata": {
                    "lockupMetadataViewModel": {
                      "title": {"content": "Second video"}
                    }
                  }
                }
              }
            }
          }
        ]
      }
    }
  ]
}
''';
