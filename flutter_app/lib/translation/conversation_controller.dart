import 'dart:async';

import 'package:flutter/foundation.dart';

import '../voice_service.dart';
import 'translation_service.dart';

/// Transient conversation only. Saving a phrase remains an explicit TravelStore action.
class ConversationMessage {
  final int id;
  final String source;
  final bool fromKorean;
  TranslationResult? result;
  bool pending = true;
  bool failed = false;
  ConversationMessage(this.id, this.source, this.fromKorean);
}

class ConversationController extends ChangeNotifier {
  final TranslationEngine engine;
  final VoiceService voice;
  final bool Function() canSpeak;
  ConversationController({
    required this.voice,
    TranslationEngine? engine,
    bool Function()? canSpeak,
  }) : engine = engine ?? DeviceTranslationEngine(),
       canSpeak = canSpeak ?? (() => true) {
    voice.addListener(_onVoice);
  }

  final List<ConversationMessage> _messages = [];
  List<ConversationMessage> get messages => List.unmodifiable(_messages);
  bool fromKorean = true, autoTts = true, busy = false;
  bool enabled = true, _disposed = false, _capture = false;
  bool captureFromKorean = true;
  int _generation = 0, _nextId = 0, _audioEpoch = 0, _micTicket = 0;
  int _recognitionBaseline = 0;
  int? playingId;
  String status = '';
  bool get recording => _capture;
  bool get speaking => playingId != null && (voice.speaking || voice.busy);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void swap() {
    fromKorean = !fromKorean;
    _notify();
  }

  void setDirection(bool korean) {
    fromKorean = korean;
    _notify();
  }

  void setAutoTts(bool value) {
    autoTts = value;
    if (!value && playingId != null) unawaited(stopAudio());
    _notify();
  }

  void setEnabled(bool value) {
    enabled = value;
    if (!value) unawaited(stopAudio());
  }

  Future<void> startMic(bool korean) async {
    if (_disposed || !enabled || busy || !engine.supported) return;
    final ticket = ++_micTicket;
    _audioEpoch++;
    _capture = false;
    playingId = null;
    _notify();
    await voice.stop();
    if (_disposed || ticket != _micTicket || !enabled) return;
    captureFromKorean = korean;
    _recognitionBaseline = voice.recognitionSerial;
    _capture = true;
    status = '';
    _notify();
    await voice.listen(korean ? 'ko' : 'en');
  }

  Future<void> finishMic() => voice.finishListening();

  void _onVoice() {
    if (_disposed) return;
    if (_capture) {
      if (voice.recognitionPhase == RecognitionPhase.completed &&
          voice.recognitionSerial > _recognitionBaseline) {
        final text = voice.finalTranscript;
        final direction = captureFromKorean;
        _capture =
            false; // Disarm before stop/translate notifies this listener.
        unawaited(send(text, fromKorean: direction));
      } else if (voice.recognitionPhase == RecognitionPhase.error ||
          voice.recognitionPhase == RecognitionPhase.idle) {
        _capture = false;
        status = voice.recognitionPhase == RecognitionPhase.error
            ? voice.status
            : '';
      }
    }
    if (playingId != null && !voice.speaking && !voice.busy) {
      playingId = null;
      if (voice.hasError) status = voice.status;
    }
    _notify();
  }

  Future<void> stopAudio() async {
    ++_micTicket;
    ++_audioEpoch;
    _capture = false;
    playingId = null;
    _notify();
    await voice.stop();
    _notify();
  }

  Future<bool> send(String raw, {bool? fromKorean}) async {
    if (_disposed || busy || !enabled) return false;
    final text = raw.trim();
    if (text.isEmpty || text.length > 1000) {
      status = 'Enter 1–1000 characters.';
      _notify();
      return false;
    }
    if (!engine.supported) {
      status = 'Translation unavailable · Android app required.';
      _notify();
      return false;
    }
    final message = ConversationMessage(
      ++_nextId,
      text,
      fromKorean ?? this.fromKorean,
    );
    _messages.add(message);
    await _translate(message);
    return true;
  }

  Future<void> retry(ConversationMessage message) async {
    if (_disposed ||
        busy ||
        !enabled ||
        !_messages.contains(message) ||
        !message.failed) {
      return;
    }
    await _translate(message);
  }

  Future<void> _translate(ConversationMessage message) async {
    final generation = _generation;
    bool current() =>
        !_disposed && generation == _generation && _messages.contains(message);
    busy = message.pending = true;
    message.failed = false;
    status = 'Checking language models…';
    _notify();
    await stopAudio();
    final audioEpoch = _audioEpoch, voiceGeneration = voice.activityGeneration;
    if (!current()) return;
    try {
      final value = await engine
          .translate(
            message.source,
            fromKorean: message.fromKorean,
            progress: (text) {
              if (current()) {
                status = text;
                _notify();
              }
            },
          )
          .timeout(const Duration(minutes: 3));
      if (!current()) return;
      if (value.trim().isEmpty || value == 'null') {
        throw StateError('Empty translation');
      }
      message.result = TranslationResult(
        message.source,
        value.trim(),
        message.fromKorean,
      );
      status = '';
    } catch (_) {
      if (!current()) return;
      message.failed = true;
      status = 'Translation failed. Connect to Wi-Fi, check storage and retry. No result was saved.';
    } finally {
      if (current()) {
        busy = message.pending = false;
        _notify();
      }
    }
    if (current() &&
        message.result != null &&
        autoTts &&
        enabled &&
        canSpeak() &&
        _audioEpoch == audioEpoch &&
        voice.activityGeneration == voiceGeneration) {
      await speak(message);
    }
  }

  Future<void> speak(ConversationMessage message) async {
    if (_disposed || !enabled || !canSpeak() || message.result == null) return;
    final wasPlaying = playingId == message.id && speaking;
    await stopAudio();
    if (_disposed || !enabled || wasPlaying || !canSpeak()) return;
    playingId = message.id;
    status = '';
    if (message.fromKorean) {
      await voice.sayEnglish(message.result!.translated);
    } else {
      await voice.say(message.result!.translated);
    }
    _notify();
  }

  void clear() {
    ++_generation;
    busy = false;
    status = '';
    _messages.clear();
    unawaited(stopAudio());
    _notify();
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;
    ++_micTicket;
    voice.removeListener(_onVoice);
    super.dispose();
  }
}
