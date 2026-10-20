import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

class VoiceService extends ChangeNotifier {
  final FlutterTts tts = FlutterTts();
  final SpeechToText stt = SpeechToText();
  String transcript = '', status = 'Korean audio uses your device voice.';
  bool listening = false, busy = false;
  int _generation = 0;
  bool _recognitionActive = false;
  Future<void> say(String text) async {
    await stop();
    try {
      final available = await tts.isLanguageAvailable('ko-KR');
      if (available != true && available != 1) {
        status = 'Korean voice is unavailable. Install a Korean TTS voice in device settings.';
      } else {
        await tts.setLanguage('ko-KR');
        await tts.setSpeechRate(0.42);
        tts.setErrorHandler((message) {
          status = 'Voice playback failed. Check your device voice settings.';
          notifyListeners();
        });
        final result = await tts.speak(text);
        status = result == 0
            ? 'Voice playback could not start.'
            : 'Korean voice requested. Use device volume controls.';
      }
    } catch (_) {
      status = 'Text-to-speech is unavailable on this device.';
    }
    notifyListeners();
  }

  Future<void> listen(String language) async {
    if (busy || listening) return;
    final generation = ++_generation;
    busy = true;
    _recognitionActive = true;
    transcript = '';
    status = 'Checking microphone and speech recognition…';
    notifyListeners();
    try {
      await tts.stop();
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
          status =
              e.errorMsg.contains('permission') ||
                  e.errorMsg.contains('not_allowed')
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
      listening = false;
      status = 'Speech recognition could not start. Check permissions, device support and network.';
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    _generation++;
    _recognitionActive = false;
    listening = false;
    try {
      await stt.cancel();
      await tts.stop();
    } catch (_) {
      /* Unsupported platform: the UI remains usable. */
    }
    notifyListeners();
  }
}
