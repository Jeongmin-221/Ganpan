import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends ChangeNotifier {
  final FlutterTts tts = FlutterTts();
  final SpeechToText stt = SpeechToText();
  String transcript = '',
      status = 'Korean audio uses your device voice.',
      activeText = '';
  bool listening = false, busy = false, speaking = false;
  double rate = .42;
  int _generation = 0;
  bool _recognitionActive = false;
  Future<void> say(String text) async {
    if (speaking && activeText == text) {
      await stop();
      return;
    }
    if (busy) return;
    final generation = ++_generation;
    _recognitionActive = false;
    listening = false;
    speaking = true;
    activeText = text;
    busy = true;
    status = 'Preparing Korean audio…';
    notifyListeners();
    bool stale() => generation != _generation;
    try {
      await stt.cancel();
      await tts.stop();
      if (stale()) return;
      final available = await tts.isLanguageAvailable('ko-KR');
      if (stale()) return;
      if (available != true && available != 1) {
        speaking = false;
        status = 'Korean voice is unavailable. Install a Korean TTS voice in device settings.';
        return;
      }
      await tts.setLanguage('ko-KR');
      if (stale()) return;
      await tts.setSpeechRate(rate);
      if (stale()) return;
      tts.setCompletionHandler(() {
        if (stale()) return;
        speaking = false;
        activeText = '';
        status = 'Audio finished.';
        notifyListeners();
      });
      tts.setErrorHandler((message) {
        if (stale()) return;
        speaking = false;
        status = 'Voice playback failed. Check your device voice settings.';
        notifyListeners();
      });
      final result = await tts.speak(text);
      if (stale()) return;
      if (result == 0) {
        speaking = false;
        status = 'Voice playback could not start.';
      } else {
        status = 'Korean voice requested. Tap the same Listen button to stop.';
      }
    } catch (_) {
      if (!stale()) {
        speaking = false;
        status = 'Text-to-speech is unavailable on this device.';
      }
    } finally {
      if (!stale()) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> listen(String language) async {
    if (busy || listening) return;
    final generation = ++_generation;
    busy = true;
    speaking = false;
    activeText = '';
    _recognitionActive = true;
    transcript = '';
    status = 'Checking microphone and speech recognition…';
    notifyListeners();
    try {
      await tts.stop();
      if (generation != _generation) return;
      final ready = await stt.initialize(
        onStatus: (s) {
          if (!_recognitionActive) return;
          listening = s == 'listening';
          if (s == 'done' || s == 'notListening') {
            status = transcript.isEmpty
                ? 'No speech recognized. Try again in a quiet place.'
                : 'Recognition complete.';
          }
          notifyListeners();
        },
        onError: (e) {
          if (!_recognitionActive) return;
          listening = false;
          final code = e.errorMsg.toLowerCase();
          status =
              code.contains('permission') ||
                  code.contains('not_allowed') ||
                  code.contains('audio') && code.contains('denied')
              ? 'Microphone permission denied. Enable it in device settings.'
              : 'Speech recognition failed (${e.errorMsg}). Check your connection and try again.';
          notifyListeners();
        },
      );
      if (generation != _generation) return;
      if (!ready) {
        status = 'Speech recognition is unavailable or permission was denied. Enable microphone access in settings or use a supported device.';
        return;
      }
      final locales = await stt.locales();
      if (generation != _generation) return;
      final matching = locales.where(
        (l) =>
            l.localeId.toLowerCase().replaceAll('_', '-').startsWith(language),
      );
      if (matching.isEmpty) {
        status = 'The selected recognition language is not installed on this device.';
        return;
      }
      listening = true;
      status = 'Listening… Speak a short phrase.';
      notifyListeners();
      await stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: matching.first.localeId,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 4),
        ),
        onResult: (r) {
          if (generation != _generation) return;
          transcript = r.recognizedWords;
          if (r.finalResult) {
            listening = false;
            status = transcript.isEmpty
                ? 'No speech recognized. Please try again.'
                : 'Recognition complete.';
          }
          notifyListeners();
        },
      );
    } catch (_) {
      if (generation == _generation) {
        listening = false;
        status = 'Speech recognition could not start. Check permissions, device support and network.';
      }
    } finally {
      if (generation == _generation) {
        busy = false;
        notifyListeners();
      }
    }
  }

  Future<void> stop() async {
    _generation++;
    _recognitionActive = false;
    listening = false;
    speaking = false;
    busy = false;
    activeText = '';
    try {
      await stt.cancel();
      await tts.stop();
    } catch (_) {
      /* Device/plugin unavailable. */
    }
    status = 'Audio and microphone stopped.';
    notifyListeners();
  }
}
