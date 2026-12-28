import 'dart:typed_data';

/// Evidence the grievance service accepts.
const Set<String> grievanceAttachmentExtensions = <String>{
  'jpg',
  'jpeg',
  'png',
  'pdf',
  'mp3',
  'wav',
};

String grievanceFileExtension(String name) {
  final String trimmed = name.trim().toLowerCase();
  final int dot = trimmed.lastIndexOf('.');
  if (dot < 0 || dot == trimmed.length - 1) {
    return '';
  }
  return trimmed.substring(dot + 1);
}

bool grievanceAttachmentAllowed(String name) {
  return grievanceAttachmentExtensions.contains(grievanceFileExtension(name));
}

/// Whether a grievance attachment is sent as audio.
bool grievanceIsAudioFile(String name) {
  final String extension = grievanceFileExtension(name);
  return extension == 'mp3' || extension == 'wav';
}

const String grievanceVoiceDescription =
    'Voice grievance - please listen to the attached audio recording.';

/// Description to submit. A voice filing with a short or empty description
/// gets the standard voice note text, as on the web.
String grievanceSubmissionDescription(
  String description, {
  required bool voice,
  int minLength = 20,
}) {
  final String text = description.trim();
  if (!voice || text.length >= minLength) {
    return text;
  }
  return text.isEmpty
      ? grievanceVoiceDescription
      : '$text. $grievanceVoiceDescription';
}

/// Name used for a recorded clip, such as `voice-note-20261209-092728.mp3`.
String grievanceVoiceFileName(Uint8List bytes, {DateTime? recordedAt}) {
  final DateTime time = recordedAt ?? DateTime.now();
  final String stamp =
      '${time.year.toString().padLeft(4, '0')}'
      '${time.month.toString().padLeft(2, '0')}'
      '${time.day.toString().padLeft(2, '0')}'
      '-'
      '${time.hour.toString().padLeft(2, '0')}'
      '${time.minute.toString().padLeft(2, '0')}'
      '${time.second.toString().padLeft(2, '0')}';
  final String extension = grievanceAudioExtension(bytes) == 'wav'
      ? 'wav'
      : 'mp3';
  return 'voice-note-$stamp.$extension';
}

/// Keeps an allowed file name. A missing extension is filled from the bytes
/// when they are JPG, PNG, PDF, MP3, or WAV.
String? grievanceUploadName(String name, Uint8List bytes) {
  final String trimmed = name.trim();
  if (grievanceAttachmentAllowed(trimmed)) {
    return trimmed;
  }
  final String sniffed = grievanceAudioExtension(bytes);
  if (sniffed.isEmpty ||
      !grievanceAttachmentExtensions.contains(sniffed)) {
    return null;
  }
  final String base = trimmed.isEmpty
      ? 'evidence'
      : trimmed.replaceFirst(RegExp(r'\.[^.\\/]+$'), '');
  return '$base.$sniffed';
}

/// `mp3`, `wav`, `jpg`, `png`, `pdf`, or empty when the bytes are none of those.
String grievanceAudioExtension(Uint8List bytes) {
  if (bytes.length >= 12 &&
      _ascii(bytes, 0, 4) == 'RIFF' &&
      _ascii(bytes, 8, 4) == 'WAVE') {
    return 'wav';
  }
  if (bytes.length >= 3 && _ascii(bytes, 0, 3) == 'ID3') {
    return 'mp3';
  }
  if (bytes.length >= 2 && bytes[0] == 0xFF && (bytes[1] & 0xE0) == 0xE0) {
    return 'mp3';
  }
  if (bytes.length >= 4 && _ascii(bytes, 0, 4) == '%PDF') {
    return 'pdf';
  }
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47) {
    return 'png';
  }
  if (bytes.length >= 3 && bytes[0] == 0xFF && bytes[1] == 0xD8 && bytes[2] == 0xFF) {
    return 'jpg';
  }
  return '';
}

String _ascii(Uint8List bytes, int start, int length) {
  return String.fromCharCodes(bytes.sublist(start, start + length));
}

/// Wraps raw PCM-16 audio in a WAV file the player and the grievance can use.
Uint8List grievanceWavFromPcm(
  Uint8List pcm, {
  required int sampleRate,
  required int channels,
}) {
  final int frame = channels * 2;
  final int dataLength = frame == 0 ? 0 : pcm.length - (pcm.length % frame);
  final BytesBuilder out = BytesBuilder(copy: false);
  void ascii(String value) => out.add(value.codeUnits);
  void u16(int value) {
    final ByteData data = ByteData(2)..setUint16(0, value, Endian.little);
    out.add(data.buffer.asUint8List());
  }

  void u32(int value) {
    final ByteData data = ByteData(4)..setUint32(0, value, Endian.little);
    out.add(data.buffer.asUint8List());
  }

  ascii('RIFF');
  u32(36 + dataLength);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1);
  u16(channels);
  u32(sampleRate);
  u32(sampleRate * frame);
  u16(frame);
  u16(16);
  ascii('data');
  u32(dataLength);
  if (dataLength > 0) {
    out.add(Uint8List.sublistView(pcm, 0, dataLength));
  }
  return out.takeBytes();
}

/// PCM-16 samples from a WAV clip, ready for an MP3 encoder.
({int sampleRate, int channels, Int16List samples})? grievancePcm16Wav(
  Uint8List bytes,
) {
  if (bytes.length < 44) {
    return null;
  }
  if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF' ||
      String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') {
    return null;
  }
  final ByteData view = ByteData.sublistView(bytes);
  int offset = 12;
  int? channels;
  int? sampleRate;
  Uint8List? data;
  while (offset + 8 <= bytes.length) {
    final String id = String.fromCharCodes(bytes.sublist(offset, offset + 4));
    final int size = view.getUint32(offset + 4, Endian.little);
    final int start = offset + 8;
    if (size < 0 || start + size > bytes.length) {
      break;
    }
    if (id == 'fmt ') {
      if (size < 16) {
        return null;
      }
      final int format = view.getUint16(start, Endian.little);
      channels = view.getUint16(start + 2, Endian.little);
      sampleRate = view.getUint32(start + 4, Endian.little);
      final int bits = view.getUint16(start + 14, Endian.little);
      if (format != 1 || bits != 16) {
        return null;
      }
    } else if (id == 'data') {
      data = Uint8List.sublistView(bytes, start, start + size);
    }
    offset = start + size + (size.isOdd ? 1 : 0);
  }
  if (channels == null ||
      sampleRate == null ||
      data == null ||
      channels < 1 ||
      channels > 2 ||
      sampleRate < 8000 ||
      data.length < 2) {
    return null;
  }
  final Int16List samples = Int16List(data.length ~/ 2);
  final ByteData dataView = ByteData.sublistView(data);
  for (int i = 0; i < samples.length; i++) {
    samples[i] = dataView.getInt16(i * 2, Endian.little);
  }
  if (samples.length < channels) {
    return null;
  }
  return (sampleRate: sampleRate, channels: channels, samples: samples);
}
