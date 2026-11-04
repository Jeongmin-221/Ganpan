import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show MissingPluginException;
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

import 'speech_failure.dart';

enum RecognitionPhase {
  idle,
  preparing,
  listening,
  recognizing,
  completed,
  error,
}

/// Shared device engine. Latest request wins; the persisted speed scale is unchanged.
class VoiceService extends ChangeNotifier {
  final FlutterTts tts = FlutterTts();
  final SpeechToText stt;
  VoiceService({SpeechToText? recognition})
    : stt = recognition ?? SpeechToText();
  String transcript = '',
      status = 'Korean audio uses your device voice.',
      activeText = '';
  bool listening = false, busy = false, speaking = false;
  bool stopFailed = false;
  double rate = .42;
  double volume = 1.0;
  bool? volumeControlSupported;
  static const volumeUnavailable =
      'Speech volume control is unavailable. Playback paused. Check your device voice engine and retry.';
  Future<bool> _applyVolume() async {
    try {
      final result = await _bounded(tts.setVolume(volume));
      volumeControlSupported = result == 1 || result == true;
    } catch (_) {
      volumeControlSupported = false;
    }
    _notify();
    return volumeControlSupported == true;
  }

  Future<void> setOutputVolume(double next) async {
    volume = next.clamp(0.0, 1.0);
    if (activeText.isNotEmpty && (speaking || busy)) {
      await _say(activeText, activeLocale, force: true);
    } else if (!await _applyVolume()) {
      status = volumeUnavailable;
      _notify();
    }
  }

  int _generation = 0;
  int get activityGeneration => _generation;
  RecognitionPhase recognitionPhase = RecognitionPhase.idle;
  int recognitionSerial = 0;
  String finalTranscript = '';
  Timer? _recognitionDeadline;
  bool _recognitionActive = false, _disposed = false, _cancelMicPending = false;
  int? _initializingRecognition;
  Future<void> _queue = Future.value();
  Timer? _watchdog;
  bool get hasError =>
      recognitionPhase == RecognitionPhase.error ||
      status.contains('unavailable') ||
      status.contains('failed') ||
      status.contains('could not');
  bool active(String text) => (speaking || busy) && activeText == text.trim();
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  bool _stale(int id) => _disposed || id != _generation;
  bool _failed(dynamic value) => value == false || value == 0 || value == -1;
  final _pendingBounds = <void Function()>{};
  Future<T> _bounded<T>(Future<T> call) {
    final result = Completer<T>();
    late Timer deadline;
    late void Function() cancel;
    void clear() {
      deadline.cancel();
      _pendingBounds.remove(cancel);
    }
    cancel = () {
      clear();
      if (!result.isCompleted) {
        result.completeError(StateError('Voice operation was superseded.'));
      }
    };
    deadline = Timer(const Duration(seconds: 8), () {
      clear();
      if (!result.isCompleted) {
        result.completeError(TimeoutException('Device voice operation timed out.'));
      }
    });
    _pendingBounds.add(cancel);
    call.then((value) {
      clear();
      if (!result.isCompleted) result.complete(value);
    }, onError: (Object error, StackTrace stack) {
      clear();
      if (!result.isCompleted) result.completeError(error, stack);
    });
    return result.future;
  }

  void _cancelBounds() {
    for (final cancel in _pendingBounds.toList()) {
      cancel();
    }
  }

  // Plugin maps native 0..1 rates; web forwards to SpeechSynthesis (normal=1).
  static double engineRate(double saved, {required bool web}) =>
      web ? (saved / .42).clamp(.5, 1.6) : saved.clamp(.2, .65);

  String activeLocale = 'ko-KR';
  Future<void> say(String text) => _say(text, 'ko-KR');
  Future<void> sayEnglish(String text) => _say(text, 'en-US');
  Future<void> _say(String text, String locale, {bool force = false}) {
    if (_disposed) return Future.value();
    text = text.trim();
    if (text.isEmpty) {
      final stopping = stop();
      final id = _generation;
      return stopping.then((_) {
        if (!_stale(id)) {
          status = 'Nothing to read. Choose a Korean word or sentence.';
          _notify();
        }
      });
    }
    if (!force && active(text) && activeLocale == locale) return stop();
    final id = ++_generation;
    _recognitionDeadline?.cancel();
    recognitionPhase = RecognitionPhase.idle;
    _watchdog?.cancel();
    _cancelMicPending =
        _cancelMicPending || _recognitionActive || listening || stt.isListening;
    _recognitionActive = false;
    listening = speaking = false;
    busy = true;
    activeText = text;
    activeLocale = locale;
    status = locale == 'ko-KR'
        ? 'Preparing Korean audio…'
        : 'Preparing English audio…';
    _notify();
    _queue = _queue.then((_) => _play(text, id, locale));
    return _queue;
  }

  Future<void> _play(String text, int id, String locale) async {
    final label = locale == 'ko-KR' ? 'Korean' : 'English';
    if (_stale(id)) return;
    try {
      if (_cancelMicPending) {
        await _bounded(stt.cancel());
        if (_stale(id)) return;
        _cancelMicPending = false;
      }
      if (_stale(id)) return;
      await _bounded(tts.stop());
      if (_stale(id)) return;
      var available = await _bounded(tts.isLanguageAvailable(locale));
      // Browser voice lists can arrive after the first user gesture. Retry the
      // local query briefly; never substitute a different language.
      if (kIsWeb) {
        for (
          var attempt = 0;
          attempt < 3 && available != true && available != 1;
          attempt++
        ) {
          await Future<void>.delayed(const Duration(milliseconds: 250));
          if (_stale(id)) return;
          available = await _bounded(tts.isLanguageAvailable(locale));
        }
      }
      if (_stale(id)) return;
      if (available != true && available != 1) {
        _finish(
          id,
          kIsWeb
              ? '$label voice is unavailable. Add a $label system voice, reopen the browser and retry. Listening lessons also offer Show text.'
              : '$label voice is unavailable. In device Settings, open Text-to-speech output, enable an engine and install $label voice data, then retry.',
        );
        return;
      }
      final language = await _bounded(tts.setLanguage(locale));
      if (_stale(id)) return;
      if (_failed(language)) throw StateError('Korean language rejected');
      // Prefer an installed offline Korean voice, then quality. Never pin a vendor ID.
      try {
        final raw = await _bounded(tts.getVoices);
        if (_stale(id)) return;
        if (raw is List) {
          final voices = raw
              .whereType<Map>()
              .where(
                (v) =>
                    v['locale'].toString().replaceAll('_', '-').toLowerCase() ==
                        locale.toLowerCase() &&
                    v['name'] is String &&
                    v['name'].toString().isNotEmpty &&
                    !(v['features']?.toString().contains('notInstalled') ??
                        false),
              )
              .toList();
          int rank(Map v) =>
              (v['network_required'].toString() == 'true' ? 0 : 1000) +
              (int.tryParse(v['quality'].toString()) ?? 0);
          voices.sort((a, b) => rank(b).compareTo(rank(a)));
          if (voices.isNotEmpty) {
            final v = voices.first;
            final result = await _bounded(
              tts.setVoice({
                'name': v['name'].toString(),
                'locale': v['locale'].toString(),
              }),
            );
            if (_failed(result)) throw StateError('Voice rejected');
          }
        }
      } catch (_) {
        if (_stale(id)) return;
        // Engines without enumeration retain the supported language default.
        final fallback = await _bounded(tts.setLanguage(locale));
        if (_failed(fallback)) rethrow;
      }
      if (_stale(id)) return;
      final speed = await _bounded(
        tts.setSpeechRate(engineRate(rate, web: kIsWeb)),
      );
      if (_stale(id)) return;
      if (_failed(speed)) throw StateError('Rate rejected');
      if (!await _applyVolume()) {
        if (!_stale(id)) _finish(id, volumeUnavailable);
        return;
      }
      if (_stale(id)) return;
      await _bounded(tts.awaitSpeakCompletion(false));
      if (_stale(id)) return;
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        await _bounded(tts.setQueueMode(0));
        if (_stale(id)) return;
      }
      tts.setStartHandler(() {
        if (_stale(id)) return;
        speaking = true;
        busy = false;
        status = 'Playing $label audio. Tap the same Listen button to stop.';
        _notify();
      });
      tts.setCompletionHandler(() => _finish(id, 'Audio finished.'));
      tts.setCancelHandler(() => _finish(id, 'Audio stopped.'));
      tts.setErrorHandler(
        (_) => _finish(
          id,
          'Voice playback failed. Check $label voice data and media volume, then retry.',
        ),
      );
      final result = await _bounded(tts.speak(text));
      if (_stale(id) || activeText != text) return;
      if (_failed(result)) {
        _finish(
          id,
          'Voice playback could not start. Check the device TTS engine and $label voice data, then retry.',
        );
      } else {
        speaking = true;
        busy = false;
        status = '$label voice requested. Tap the same Listen button to stop.';
        _watchdog = Timer(const Duration(seconds: 60), () {
          if (!_stale(id) && speaking) {
            unawaited(stop());
            status = 'Voice playback failed to finish. Please retry.';
            _notify();
          }
        });
      }
    } catch (_) {
      if (!_stale(id)) {
        unawaited(_stopTts());
        _finish(
          id,
          'Text-to-speech is unavailable on this device. Check the TTS engine and $label voice data, then retry.',
        );
      }
    } finally {
      if (!_stale(id)) {
        busy = false;
        _notify();
      }
    }
  }

  void _finish(int id, String message) {
    if (_stale(id)) return;
    _watchdog?.cancel();
    speaking = busy = false;
    activeText = '';
    status = message;
    _notify();
  }

  Future<void> handleAppLifecycleState(AppLifecycleState state) async {
    // Android's permission sheet can produce inactive, not a user cancellation.
    // A real background/hidden/detached transition must still cancel the request.
    if (state == AppLifecycleState.resumed) return;
    if (state == AppLifecycleState.inactive &&
        _initializingRecognition == _generation &&
        _recognitionActive) {
      return;
    }
    await stop();
  }

  Future<void> listen(String language) async {
    if (_disposed || listening || _recognitionActive) return;
    _watchdog?.cancel();
    final generation = ++_generation;
    _recognitionDeadline?.cancel();
    recognitionPhase = RecognitionPhase.preparing;
    finalTranscript = '';
    busy = true;
    speaking = false;
    activeText = '';
    _recognitionActive = true;
    transcript = '';
    status = 'Checking microphone and speech recognition…';
    _notify();
    try {
      await _bounded(tts.stop());
      if (_stale(generation)) return;
      void onStatus(String s) {
        if (!_recognitionActive || _stale(generation)) return;
        listening = s == 'listening';
        if (listening) recognitionPhase = RecognitionPhase.listening;
        if (s == 'done' || s == 'notListening') {
          // A platform may report notListening before its final words.
          // Keep the session alive; only onResult commits a transcript.
          recognitionPhase = RecognitionPhase.recognizing;
          status = 'Recognizing…';
          _waitForFinal(generation);
        }
        _notify();
      }

      void onError(dynamic e) {
        if (!_recognitionActive || _stale(generation)) return;
        listening = busy = false;
        _recognitionDeadline?.cancel();
        _recognitionActive = false;
        recognitionPhase = RecognitionPhase.error;
        status = speechFailureMessage(classifySpeechFailure(e.errorMsg));
        _notify();
      }

      _initializingRecognition = generation;
      bool ready;
      try {
        ready = await stt.initialize(onStatus: onStatus, onError: onError);
      } finally {
        if (_initializingRecognition == generation) {
          _initializingRecognition = null;
        }
      }
      if (_stale(generation)) return;
      stt.statusListener = onStatus;
      stt.errorListener = onError;

      if (_stale(generation)) return;
      if (!ready) {
        recognitionPhase = RecognitionPhase.error;
        _recognitionActive = false;
        // Preserve a specific permission error already reported by initialize.
        if (status == 'Checking microphone and speech recognition…') {
          var failure = SpeechFailure.unavailable;
          try {
            if (!await stt.hasPermission) failure = SpeechFailure.permission;
          } catch (_) {
            // A missing permission-query API does not prove a permission denial.
          }
          if (_stale(generation)) return;
          status = speechFailureMessage(failure);
        }
        return;
      }
      if (!_recognitionActive) return;
      final locales = await stt.locales();
      if (_stale(generation) || !_recognitionActive) return;
      final matching = locales.where(
        (l) =>
            l.localeId.toLowerCase().replaceAll('_', '-').startsWith(language),
      );
      if (matching.isEmpty) {
        recognitionPhase = RecognitionPhase.error;
        _recognitionActive = false;
        status = 'The selected recognition language is not installed on this device.';
        return;
      }
      listening = true;
      recognitionPhase = RecognitionPhase.listening;
      status = 'Listening… Speak a short phrase.';
      _notify();
      await stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: matching.first.localeId,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 4),
        ),
        onResult: (r) {
          if (_stale(generation) || !_recognitionActive) return;
          transcript = r.recognizedWords;
          if (r.finalResult) {
            _recognitionDeadline?.cancel();
            _recognitionActive = false;
            listening = false;
            busy = false;
            finalTranscript = transcript.trim();
            recognitionPhase = finalTranscript.isEmpty
                ? RecognitionPhase.error
                : RecognitionPhase.completed;
            if (finalTranscript.isNotEmpty) recognitionSerial++;
            status = transcript.isEmpty
                ? 'No speech recognized. Please try again.'
                : 'Recognition complete.';
          }
          _notify();
        },
      );
    } catch (_) {
      if (!_stale(generation)) {
        listening = false;
        _recognitionActive = false;
        recognitionPhase = RecognitionPhase.error;
        status = speechFailureMessage(SpeechFailure.other);
      }
    } finally {
      if (!_stale(generation)) {
        busy = false;
        _notify();
      }
    }
  }

  void _waitForFinal(int generation) {
    if (_recognitionDeadline?.isActive ?? false) return;
    _recognitionDeadline = Timer(const Duration(seconds: 5), () {
      _recognitionDeadline = null;
      if (_stale(generation) || !_recognitionActive) return;
      _recognitionActive = false;
      listening = busy = false;
      recognitionPhase = RecognitionPhase.error;
      status = 'No speech recognized. Please try again.';
      unawaited(_bounded(stt.cancel()).catchError((_) {}));
      _notify();
    });
  }

  /// Finish this utterance and wait for the recognizer's final result.
  /// Unlike stop/cancel, this does not invalidate the current callbacks.
  Future<void> finishListening() async {
    if (!_recognitionActive ||
        _disposed ||
        recognitionPhase == RecognitionPhase.recognizing) {
      return;
    }
    final generation = _generation;
    listening = false;
    recognitionPhase = RecognitionPhase.recognizing;
    status = 'Recognizing…';
    _notify();
    _waitForFinal(generation);
    try {
      await _bounded(stt.stop());
    } catch (_) {
      if (_stale(generation) || !_recognitionActive) return;
      _recognitionActive = false;
      _recognitionDeadline?.cancel();
      recognitionPhase = RecognitionPhase.error;
      status = speechFailureMessage(SpeechFailure.other);
      _notify();
    }
  }

  Future<bool> _stopTts({bool bounded = true}) async {
    try {
      final call = tts.stop();
      return !_failed(await (bounded ? _bounded(call) : call));
    } on MissingPluginException {
      return true; // No native engine exists to stop on this platform.
    } catch (_) {
      return false;
    }
  }

  Future<void> stop() => _disposed ? Future.value() : _stop(bounded: true);

  /// Route disposal must not create a new deadline that outlives its owner.
  /// Invalidate playback synchronously, send both native stop requests, and
  /// ignore stale completions. Explicit Stop still waits with a bounded timeout.
  void stopOnExit() => unawaited(_stop(bounded: false));

  Future<void> _stop({required bool bounded}) async {
    final id = ++_generation;
    _cancelBounds();
    _recognitionDeadline?.cancel();
    _recognitionDeadline = null;
    recognitionPhase = RecognitionPhase.idle;
    _watchdog?.cancel();
    final cancelMic =
        _cancelMicPending || _recognitionActive || listening || stt.isListening;
    _cancelMicPending = false;
    _recognitionActive = false;
    listening = speaking = busy = false;
    stopFailed = false;
    activeText = '';
    status = 'Audio and microphone stopped.';
    // Failure of one plugin must not prevent the other from stopping.
    final stopped = await Future.wait([
      _stopTts(bounded: bounded),
      if (cancelMic)
        (bounded ? _bounded(stt.cancel()) : stt.cancel()).then(
          (_) => true,
          onError: (Object _) => false,
        ),
    ]);
    if (!_stale(id)) {
      stopFailed = stopped.any((value) => !value);
      if (stopFailed) status = 'Voice playback failed to finish. Please retry.';
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    stopOnExit();
    super.dispose();
  }
}
