import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/api_result.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/grievances/data/grievance_files.dart';
import 'package:open_agri_net/features/grievances/presentation/grievance_evidence_file.dart';

void main() {
  test('attachment list accepts an empty data array', () {
    expect(
      grievanceAttachmentsFromResponse(<String, Object?>{
        'data': <Object>[],
        'message': 'Success',
        'status': 'success',
      }),
      isEmpty,
    );

    final List<DaGrievanceAttachment> files = grievanceAttachmentsFromResponse(
      <String, Object?>{
        'data': <Object>[
          <String, Object?>{
            'attachment_id': 'ATT-1',
            'document_label': 'Receipt',
            'file_name': 'Receipt.pdf',
            'file_size': 2516582,
          },
        ],
      },
    );
    expect(files, hasLength(1));
    expect(files.single.id, 'ATT-1');
    expect(files.single.name, 'Receipt.pdf');
    expect(files.single.label, 'Receipt');
    expect(files.single.sizeLabel, '2.4 MB');
    expect(files.single.isAudio, isFalse);
    expect(grievanceFileIsPdf('Receipt.pdf', null, Uint8List(0)), isTrue);
    expect(
      grievanceFileIsPdf(
        'scan.bin',
        'application/pdf',
        Uint8List.fromList(<int>[0x25, 0x50, 0x44, 0x46]),
      ),
      isTrue,
    );
    expect(grievanceFileIsPdf('group.png', 'image/png', Uint8List(0)), isFalse);

    final List<DaGrievanceAttachment> media = grievanceAttachmentsFromResponse(
      <String, Object?>{
        'data': <Object>[
          <String, Object?>{
            'file_name': 'group.png',
            'mime_type': 'image/png',
            'name': 'GR-ATT-002870',
            'scan_status': 'Clean',
            'size_bytes': 12729,
            'creation': '2026-12-07 14:36:05.617376',
          },
          <String, Object?>{
            'file_name': 'voice-note-20261207-090353.mp3',
            'mime_type': 'audio/mpeg',
            'name': 'GR-ATT-002871',
            'scan_status': 'Clean',
            'size_bytes': 18432,
          },
        ],
      },
    );
    expect(media.first.isAudio, isFalse);
    expect(media.first.isReady, isTrue);
    expect(media.first.createdAt, '2026-12-07 14:36:05.617376');
    expect(media.last.isAudio, isTrue);
    expect(media.last.id, 'GR-ATT-002871');
  });

  test('raise grievance posts the form fields and files together', () async {
    final _Script script = _Script();
    script.payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode(<String, Object?>{
          'status': 'success',
          'message': 'Success',
          'data': <String, Object?>{
            'ticket_number': '0-C01-0004-0',
            'status': 'Submitted',
            'attachments': <Object>[
              <String, Object?>{
                'attachment': 'GR-ATT-002870',
                'file_name': 'group.png',
                'mime_type': 'image/png',
                'size_bytes': 12729,
              },
              <String, Object?>{
                'attachment': 'GR-ATT-002871',
                'file_name': 'voice-note-20261207-090353.mp3',
                'mime_type': 'audio/mpeg',
                'size_bytes': 18432,
              },
            ],
          },
        }),
      ),
    );
    final DaServicesApi api = DaServicesApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );
    final ApiResult result = await api.raiseGrievance(
      <String, Object?>{
        'subject': 'testing raise grievence 7 dec',
        'description': 'Voice grievance - please listen to the attached audio',
        'priority': 'Medium',
        'raised_for': 'Self',
        'submitter_type': 'Development Agent',
        'consent_given': 1,
        'is_anonymous': 1,
        'client_op_id': '900bbd76-1aaa-4546-88c6-aa295d5c876d',
      },
      files: <({String name, List<int> bytes})>[
        (name: 'group.png', bytes: <int>[1, 2, 3]),
        (name: 'voice-note.mp3', bytes: <int>[4, 5]),
      ],
    );
    expect(result.ok, isTrue);
    expect(grievanceRaisedTicketId(result), '0-C01-0004-0');
    final List<DaGrievanceAttachment> saved = grievanceAttachmentsFromResponse(
      result.json,
    );
    expect(saved.map((DaGrievanceAttachment file) => file.id), <String>[
      'GR-ATT-002870',
      'GR-ATT-002871',
    ]);
    expect(saved.first.sizeLabel, '12 KB');
    final http.MultipartRequest sent = script.last! as http.MultipartRequest;
    expect(sent.method, 'POST');
    expect(sent.url.path, '/v1/da-services/grievances');
    expect(sent.fields['subject'], 'testing raise grievence 7 dec');
    expect(sent.fields['raised_for'], 'Self');
    expect(sent.fields['consent_given'], '1');
    expect(sent.fields['client_op_id'], '900bbd76-1aaa-4546-88c6-aa295d5c876d');
    expect(sent.files, hasLength(2));
    expect(
      sent.files.map((http.MultipartFile file) => file.field),
      everyElement('files'),
    );
    expect(
      sent.files.map((http.MultipartFile file) => file.filename),
      <String?>['group.png', 'voice-note.mp3'],
    );
  });

  test('grievance send keeps jpg png pdf mp3 and wav only', () async {
    final _Script script = _Script();
    final DaServicesApi api = DaServicesApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );
    await api.raiseGrievance(
      <String, Object?>{'subject': 'types'},
      files: <({String name, List<int> bytes})>[
        (name: 'photo.jpg', bytes: <int>[1]),
        (name: 'photo.jpeg', bytes: <int>[2]),
        (name: 'scan.png', bytes: <int>[3]),
        (name: 'note.pdf', bytes: <int>[4]),
        (name: 'voice-note.mp3', bytes: <int>[5]),
        (name: 'clip.wav', bytes: <int>[6]),
        (name: 'voice-note.m4a', bytes: <int>[7]),
        (name: 'anim.gif', bytes: <int>[8]),
      ],
    );
    final http.MultipartRequest sent = script.last! as http.MultipartRequest;
    expect(
      sent.files.map((http.MultipartFile file) => file.filename),
      <String?>[
        'photo.jpg',
        'photo.jpeg',
        'scan.png',
        'note.pdf',
        'voice-note.mp3',
        'clip.wav',
      ],
    );

    script.last = null;
    final ApiResult blocked = await api.uploadGrievanceAttachment(
      ticketId: '0-C01-0004-0',
      fileName: 'voice-note.m4a',
      bytes: <int>[1, 2, 3],
    );
    expect(blocked.ok, isFalse);
    expect(script.last, isNull);

    final Uint8List wav = _pcmWav(<int>[0, 1000, -1000]);
    final ({int sampleRate, int channels, Int16List samples})? pcm =
        grievancePcm16Wav(wav);
    expect(pcm?.sampleRate, 16000);
    expect(pcm?.channels, 1);
    expect(pcm?.samples, <int>[0, 1000, -1000]);
    expect(grievancePcm16Wav(Uint8List.fromList(<int>[1, 2, 3])), isNull);
    final Uint8List wrapped = grievanceWavFromPcm(
      Uint8List.fromList(<int>[0, 0, 0xE8, 0x03, 0x18, 0xFC]),
      sampleRate: 44100,
      channels: 1,
    );
    final ({int sampleRate, int channels, Int16List samples})? roundTrip =
        grievancePcm16Wav(wrapped);
    expect(roundTrip?.sampleRate, 44100);
    expect(roundTrip?.channels, 1);
    expect(roundTrip?.samples, <int>[0, 1000, -1000]);
    expect(
      grievanceVoiceFileName(wav, recordedAt: DateTime(2026, 12, 9, 9, 27, 28)),
      'voice-note-20261209-092728.wav',
    );
    expect(
      grievanceVoiceFileName(
        Uint8List.fromList(<int>[0x49, 0x44, 0x33, 1]),
        recordedAt: DateTime(2026, 12, 9, 9, 27, 28),
      ),
      'voice-note-20261209-092728.mp3',
    );
    expect(
      grievanceUploadName('clip', Uint8List.fromList(<int>[0x49, 0x44, 0x33])),
      'clip.mp3',
    );
    expect(grievanceUploadName('note.m4a', Uint8List.fromList(<int>[1])), isNull);
  });

  test('upload posts form-data and view reads the file', () async {
    final _Script script = _Script();
    final DaServicesApi api = DaServicesApi(
      ApiClient(client: script, baseUrl: 'https://example.test'),
    );

    final ApiResult uploaded = await api.uploadGrievanceAttachment(
      ticketId: '0-C01-0004-0',
      fileName: 'money.png',
      bytes: <int>[1, 2, 3],
    );
    expect(uploaded.ok, isTrue);
    final http.MultipartRequest sent = script.last! as http.MultipartRequest;
    expect(sent.method, 'POST');
    expect(
      sent.url.path,
      '/v1/da-services/grievances/0-C01-0004-0/attachments',
    );
    expect(sent.fields, isEmpty);
    expect(sent.files.single.field, 'files');
    expect(sent.files.single.filename, 'money.png');
    script.payload = Uint8List.fromList(
      utf8.encode(
        jsonEncode(<String, Object?>{
          'status': 'success',
          'data': <Object>[
            <String, Object?>{
              'attachment': 'GR-ATT-002878',
              'file_name': 'money.png',
              'mime_type': 'image/png',
              'scan_status': 'Pending',
              'size_bytes': 24599,
            },
          ],
        }),
      ),
    );
    final List<DaGrievanceAttachment> created =
        grievanceAttachmentsFromResponse(
          (await api.uploadGrievanceAttachment(
            ticketId: '0-C01-0004-0',
            fileName: 'money.png',
            bytes: <int>[1, 2, 3],
          )).json,
        );
    expect(created.single.id, 'GR-ATT-002878');
    expect(created.single.name, 'money.png');
    expect(created.single.sizeLabel, '24 KB');
    expect(created.single.isReady, isFalse);
    expect(created.single.scanStatus, 'Pending');
    expect(sent.headers.containsKey('content-type'), isFalse);

    final ApiResult listed = await api.grievanceAttachments('0-004-0002-0');
    expect(listed.ok, isTrue);
    expect(script.last!.method, 'GET');
    expect(
      script.last!.url.path,
      '/v1/da-services/grievances/0-004-0002-0/attachments',
    );

    script
      ..statusCode = 200
      ..payload = Uint8List.fromList(<int>[0xFF, 0xD8, 0xFF])
      ..contentType = 'image/jpeg';
    final ApiResult viewed = await api.viewGrievanceAttachment(
      ticketId: '0-004-0002-0',
      attachmentId: 'ATT-1',
    );
    expect(viewed.ok, isTrue);
    expect(viewed.bytes, <int>[0xFF, 0xD8, 0xFF]);
    expect(viewed.contentType, 'image/jpeg');
    expect(
      script.last!.url.path,
      '/v1/da-services/grievances/0-004-0002-0/attachments/ATT-1/view',
    );

    script
      ..statusCode = 503
      ..contentType = 'application/json'
      ..payload = Uint8List.fromList(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'code': 'SERVICE_UNAVAILABLE',
            'details': <String, Object?>{},
            'message': 'Grievance Service is currently unavailable. Try again shortly.',
            'status': 'error',
          }),
        ),
      );
    final ApiResult down = await api.uploadGrievanceAttachment(
      ticketId: '0-004-0002-0',
      fileName: 'Receipt.pdf',
      bytes: <int>[1],
      documentLabel: 'Receipt',
    );
    expect(down.ok, isFalse);
    expect(down.status, ApiStatus.server);
    expect(
      down.message,
      'Grievance Service is currently unavailable. Try again shortly.',
    );
  });
}

Uint8List _pcmWav(List<int> samples) {
  final BytesBuilder bytes = BytesBuilder();
  void ascii(String value) => bytes.add(value.codeUnits);
  void u16(int value) {
    final ByteData data = ByteData(2)..setUint16(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  void u32(int value) {
    final ByteData data = ByteData(4)..setUint32(0, value, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }

  final int dataBytes = samples.length * 2;
  ascii('RIFF');
  u32(36 + dataBytes);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1);
  u16(1);
  u32(16000);
  u32(32000);
  u16(2);
  u16(16);
  ascii('data');
  u32(dataBytes);
  for (final int sample in samples) {
    final ByteData data = ByteData(2)..setInt16(0, sample, Endian.little);
    bytes.add(data.buffer.asUint8List());
  }
  return bytes.toBytes();
}

class _Script extends http.BaseClient {
  http.BaseRequest? last;
  int statusCode = 200;
  Uint8List payload = Uint8List.fromList(
    utf8.encode('{"status":"success","data":[]}'),
  );
  String contentType = 'application/json';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request;
    return http.StreamedResponse(
      Stream<List<int>>.value(payload),
      statusCode,
      headers: <String, String>{'content-type': contentType},
    );
  }
}
