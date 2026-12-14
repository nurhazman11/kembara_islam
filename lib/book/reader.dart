import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Read only on explicit request and never substitute an unrelated language.
class MalayReader {
  MalayReader(this.onFinish, this.onError);
  final VoidCallback onFinish, onError;
  FlutterTts? _engine;
  int _request = 0;

  Future<void> start(String words) async {
    final id = ++_request;
    try {
      final tts = _engine ??= FlutterTts();
      tts.setCompletionHandler(() {
        if (id == _request) onFinish();
      });
      tts.setErrorHandler((_) {
        if (id == _request) onError();
      });
      var locale = 'ms-MY';
      if (await tts.isLanguageAvailable(locale) != true) {
        locale = 'ms';
        if (await tts.isLanguageAvailable(locale) != true) {
          if (id == _request) onError();
          return;
        }
      }
      if (id != _request) return;
      await tts.setLanguage(locale);
      await tts.setSpeechRate(kIsWeb ? .94 : .48);
      if (id != _request) return;
      if (await tts.speak(words) == 0 && id == _request) onError();
    } catch (_) {
      if (id == _request) onError();
    }
  }

  Future<void> stop() async {
    _request++;
    try {
      await _engine?.stop();
    } catch (_) {
      /* Device was disconnected. */
    }
  }
}
