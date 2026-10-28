import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Speaks the text of the screen that is open. One voice at a time.
class ReadAloud {
  ReadAloud._();

  static final ReadAloud instance = ReadAloud._();

  FlutterTts? _engine;
  String? _activeId;

  /// Starts [text] for [id]. A second call for the same id stops it.
  Future<void> toggle({
    required String id,
    required String text,
    required String languageCode,
  }) async {
    final String spoken = text.trim();
    if (spoken.isEmpty) {
      return;
    }
    try {
      final FlutterTts engine = _engine ??= FlutterTts();
      if (_activeId == id) {
        await _stop(engine);
        return;
      }
      await engine.stop();
      _activeId = id;
      await engine.setLanguage(await _language(engine, languageCode));
      engine.setCompletionHandler(() {
        if (_activeId == id) {
          _activeId = null;
        }
      });
      engine.setCancelHandler(() {
        if (_activeId == id) {
          _activeId = null;
        }
      });
      await engine.speak(spoken);
    } on Object catch (error, stackTrace) {
      _activeId = null;
      debugPrint('Read aloud failed: $error\n$stackTrace');
    }
  }

  /// Stops speech started by [id]. Other screens keep talking.
  Future<void> stop(String id) async {
    final FlutterTts? engine = _engine;
    if (engine == null || _activeId != id) {
      return;
    }
    try {
      await _stop(engine);
    } on Object catch (error, stackTrace) {
      _activeId = null;
      debugPrint('Read aloud stop failed: $error\n$stackTrace');
    }
  }

  Future<void> _stop(FlutterTts engine) async {
    _activeId = null;
    await engine.stop();
  }

  Future<String> _language(FlutterTts engine, String languageCode) async {
    final String preferred = languageCode == 'am' ? 'am-ET' : 'en-US';
    final Object? available = await engine.isLanguageAvailable(preferred);
    if (available == true || available == 1) {
      return preferred;
    }
    return 'en-US';
  }
}
