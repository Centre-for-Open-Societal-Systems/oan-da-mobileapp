import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter_lame/flutter_lame.dart';

import 'grievance_files.dart';

/// Opens the LAME library that ships inside the Android app.
///
/// A background isolate cannot `dlopen` the short name `libmp3lame.so`.
/// The absolute path from the app's native library folder can.
class _AndroidLameLoader extends LameLibraryLoader {
  _AndroidLameLoader(this.path);

  final String path;

  @override
  DynamicLibrary load() => DynamicLibrary.open(path);
}

bool _androidLameReady() {
  final String? path = _bundledLamePath();
  if (path == null) {
    debugPrint('Grievance voice: libmp3lame.so was not found in the app');
    return false;
  }
  lameLoader = _AndroidLameLoader(path);
  try {
    DynamicLibrary.open(path);
  } on Object catch (error) {
    debugPrint('Grievance voice: libmp3lame.so failed to open: $error');
    return false;
  }
  return true;
}

String? _bundledLamePath() {
  try {
    final String maps = File('/proc/self/maps').readAsStringSync();
    final RegExp directory = RegExp(r'(\S+)/libflutter\.so');
    for (final RegExpMatch match in directory.allMatches(maps)) {
      final String? folder = match.group(1);
      if (folder == null) {
        continue;
      }
      final String path = '$folder/libmp3lame.so';
      if (File(path).existsSync()) {
        return path;
      }
    }
  } on Object catch (error) {
    debugPrint('Grievance voice: could not locate libmp3lame.so: $error');
  }
  return null;
}

/// Turns a recorded WAV clip into an MP3. The grievance post sends this file
/// and nothing else for the voice note.
Future<Uint8List?> grievanceWavToMp3(Uint8List wav) async {
  final ({int sampleRate, int channels, Int16List samples})? pcm =
      grievancePcm16Wav(wav);
  if (pcm == null) {
    debugPrint('Grievance voice MP3 encode skipped: the recording is not PCM WAV');
    return null;
  }
  if (Platform.isAndroid && !_androidLameReady()) {
    return null;
  }
  final Int16List left;
  final Int16List? right;
  if (pcm.channels == 1) {
    left = pcm.samples;
    right = null;
  } else {
    final int frames = pcm.samples.length ~/ 2;
    left = Int16List(frames);
    right = Int16List(frames);
    for (int i = 0; i < frames; i++) {
      left[i] = pcm.samples[i * 2];
      right[i] = pcm.samples[i * 2 + 1];
    }
  }
  final LameMp3Encoder encoder = LameMp3Encoder(
    sampleRate: pcm.sampleRate,
    numChannels: pcm.channels,
    bitRate: 64,
  );
  try {
    final BytesBuilder out = BytesBuilder(copy: false);
    const int chunk = 1152;
    for (int offset = 0; offset < left.length; offset += chunk) {
      final int end = offset + chunk < left.length ? offset + chunk : left.length;
      final Int16List leftChunk = left.sublist(offset, end);
      // Mono still needs a real right buffer. A null pointer makes the
      // encoder abort and the clip never reaches the grievance.
      final Int16List rightChunk = right == null
          ? leftChunk
          : right.sublist(offset, end);
      final Uint8List? frame = await encoder
          .encode(leftChannel: leftChunk, rightChannel: rightChunk)
          .timeout(const Duration(seconds: 15));
      if (frame != null && frame.isNotEmpty) {
        out.add(frame);
      }
    }
    final Uint8List? tail = await encoder.flush().timeout(
      const Duration(seconds: 5),
    );
    if (tail != null && tail.isNotEmpty) {
      out.add(tail);
    }
    final Uint8List mp3 = out.takeBytes();
    if (mp3.length < 4) {
      debugPrint('Grievance voice MP3 encode was empty; WAV will be sent');
      return null;
    }
    return mp3;
  } on Object catch (error) {
    debugPrint('Grievance voice MP3 encode failed; WAV will be sent: $error');
    return null;
  } finally {
    try {
      await encoder.close().timeout(const Duration(seconds: 2));
    } on Object {
      // The encoder isolate may already have stopped.
    }
  }
}
