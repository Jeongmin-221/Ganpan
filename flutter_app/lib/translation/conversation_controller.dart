import 'dart:async';

import 'package:flutter/foundation.dart';

import '../voice_service.dart';
import '../l10n/ui_messages.dart';
import 'translation_configuration.dart';
import 'translation_messages.dart';
import 'translation_service.dart';
import 'hy_terminology.dart';
import 'hy_c_translation_engine.dart';

/// Transient conversation only. Saving a phrase remains an explicit TravelStore action.
class ConversationMessage {
  final int id;
  final String source;
  final bool fromKorean;
  TranslationResult? result;
  bool pending = true;
  bool failed = false;
  TranslationFailureCode? failure;
  ConversationMessage(this.id, this.source, this.fromKorean);
}

class ConversationController extends ChangeNotifier {
  final TranslationEngine _engine;
  TranslationEngine get engine => _engine;
  final bool _ownsEngine;
  final VoiceService voice;
  final bool Function() canSpeak;
  final Duration audioPreparationTimeout;
  ConversationController({
    required this.voice,
    TranslationEngine? engine,
    bool Function()? canSpeak,
    this.audioPreparationTimeout = const Duration(seconds: 10),
  }) : _engine = engine ?? TranslationConfiguration.create(),
       _ownsEngine = engine == null,
       canSpeak = canSpeak ?? (() => true) {
    voice.addListener(_onVoice);
    unawaited(refreshModelAvailability());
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
  bool modelReady = true, modelChecking = false;
  Future<void>? _modelCheck;
  bool get requiresModel => engine is HyCTranslationEngine;
  bool get canTranslate =>
      engine.supported && modelReady && !modelChecking && !busy;
  Future<void> refreshModelAvailability() {
    if (_disposed || !requiresModel) return Future.value();
    if (_modelCheck != null) return _modelCheck!;
    modelChecking = true;
    modelReady = false;
    _notify();
    final current = engine as HyCTranslationEngine;
    final job = () async {
      try {
        final ready = current.models.supported && await current.models.exists();
        if (!_disposed) modelReady = ready;
      } catch (_) {
        if (!_disposed) modelReady = false;
      } finally {
        if (!_disposed) {
          modelChecking = false;
          _notify();
        }
      }
    }();
    _modelCheck = job;
    return job.whenComplete(() => _modelCheck = null);
  }

  ConversationMessage? _activeMessage;
  final Set<String> _confirmedSenses = {};
  Set<String> get confirmedTermSenses => Set.unmodifiable(_confirmedSenses);
  void confirmTermSense(String sense, bool confirmed) {
    if (busy || !HyTerminology.senseLabels.containsKey(sense)) return;
    if (confirmed) {
      _confirmedSenses.add(sense);
    } else {
      _confirmedSenses.remove(sense);
    }
    _notify();
  }

  void cancelTranslation() {
    if (!busy || engine is! ManagedTranslationEngine) return;
    ++_generation;
    if (engine is ManagedTranslationEngine) {
      (engine as ManagedTranslationEngine).cancel();
    }
    final message = _activeMessage;
    if (message != null) {
      message.pending = false;
      message.failed = true;
      message.failure = TranslationFailureCode.cancelled;
    }
    _activeMessage = null;
    busy = false;
    status = translationFailureMessage(TranslationFailureCode.cancelled);
    _notify();
  }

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
    if (value) unawaited(refreshModelAvailability());
    if (!value) {
      cancelTranslation();
      unawaited(stopAudio());
    }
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
    if (voice.stopFailed) {
      status = UiMessages.m093;
      _notify();
      return;
    }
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

  Future<bool> stopAudio() async {
    ++_micTicket;
    final epoch = ++_audioEpoch;
    _capture = false;
    playingId = null;
    _notify();
    try {
      await voice.stop().timeout(audioPreparationTimeout);
      if (_disposed || epoch != _audioEpoch) return false;
      if (voice.stopFailed) {
        throw const TranslationFailure(TranslationFailureCode.audioPreparation);
      }
      _notify();
      return true;
    } catch (_) {
      if (!_disposed && epoch == _audioEpoch) {
        status = UiMessages.m093;
        _notify();
      }
      return false;
    }
  }

  static const inputLengthMessage = 'Enter 1–1000 characters.';

  /// Clears a stale input-length warning once the user edits the text.
  void clearInputWarning() {
    if (status != inputLengthMessage) return;
    status = '';
    _notify();
  }

  Future<bool> send(String raw, {bool? fromKorean}) async {
    if (_disposed || busy || !enabled) return false;
    final text = raw.trim();
    if (text.isEmpty || text.length > 1000) {
      status = inputLengthMessage;
      _notify();
      return false;
    }
    if (!engine.supported) {
      status = translationFailureMessage(
        TranslationFailureCode.unsupportedPlatform,
      );
      _notify();
      return false;
    }
    if (requiresModel) {
      if (_modelCheck != null) await _modelCheck;
      if (_disposed || busy || !enabled) return false;
      if (!modelReady) {
        status = UiMessages.sModelNeeded;
        _notify();
        return false;
      }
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
    _activeMessage = message;
    message.failed = false;
    message.failure = null;
    message.result = null;
    final confirmedSenses = Set<String>.of(_confirmedSenses);
    status = 'Checking the existing HY-C model…';
    _notify();
    int? audioEpoch, voiceGeneration;
    try {
      final stopped = await stopAudio();
      if (!current()) return;
      if (!stopped) {
        throw const TranslationFailure(TranslationFailureCode.audioPreparation);
      }
      audioEpoch = _audioEpoch;
      voiceGeneration = voice.activityGeneration;
      final value = await translateWithMetadata(
        engine,
        message.source,
        fromKorean: message.fromKorean,
        confirmedSenses: confirmedSenses,
        progress: (text) {
          if (current()) {
            status = text;
            _notify();
          }
        },
      ).timeout(const Duration(minutes: 3));
      if (!current()) return;
      if (value.translated.trim().isEmpty || value.translated == 'null') {
        throw StateError('Empty translation');
      }
      message.result = value;
      status = '';
    } on TimeoutException {
      if (!current()) return;
      if (engine is ManagedTranslationEngine) {
        (engine as ManagedTranslationEngine).cancel();
      }
      message.failed = true;
      message.failure = TranslationFailureCode.timeout;
      status = translationFailureMessage(TranslationFailureCode.timeout);
    } on TranslationFailure catch (error) {
      if (!current()) return;
      message.failed = true;
      message.failure = error.code;
      status = translationFailureMessage(error.code);
    } catch (_) {
      if (!current()) return;
      message.failed = true;
      status = translationFailureMessage(
        TranslationFailureCode.invalidResponse,
      );
    } finally {
      if (current()) {
        busy = message.pending = false;
        _activeMessage = null;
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
    final stopped = await stopAudio();
    if (!stopped || _disposed || !enabled || wasPlaying || !canSpeak()) return;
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
    cancelTranslation();
    ++_generation;
    busy = false;
    status = '';
    _messages.clear();
    unawaited(stopAudio());
    _notify();
  }

  @override
  void dispose() {
    cancelTranslation();
    if (_ownsEngine && engine is ManagedTranslationEngine) {
      (engine as ManagedTranslationEngine).dispose();
    }
    _disposed = true;
    ++_generation;
    ++_micTicket;
    voice.removeListener(_onVoice);
    super.dispose();
  }
}
