// Lightweight pure-Dart checks, NOT Android/Flutter widget or model QA.
// Run from flutter_app: dart --enable-asserts tool/qa_p1_p2_check.dart
import 'dart:convert';
import 'dart:io';

import 'package:ganpan/content.dart';
import 'package:ganpan/models/learning_identity.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/speech_failure.dart';

void check(bool value, String reason) {
  if (!value) throw StateError(reason);
}

void main() {
  final studied = curriculum
      .expand((s) => s.questions)
      .map((q) => q.cardId)
      .toSet();
  check(studied.length == 26, 'Keep existing question/card IDs');
  check(curriculum.length == 28, 'Keep 28 stages');
  final learned = {for (final id in studied) id: true};
  check(
    allContent.every((w) => sharedLearningValue(w.id, learned) == true),
    'All 36 presentations must link to path learning',
  );
  check(sharedLearningPairs.length == 10, 'Only ten reviewed pairs');
  check(
    sharedLearningValue('coffee', {
          'coffee': 'review',
          'sign:coffee': 'known',
        }) ==
        'review',
    'Do not overwrite own saved state',
  );
  const homonym = Word(
    'unrelated:coffee',
    '커피',
    'Different meaning',
    '',
    '',
    '',
    '',
  );
  check(
    uniqueWords([allContent.first, homonym]).length == 2,
    'Same spelling must not merge different IDs/senses',
  );
  stdout.writeln(
    'PASS F03: identity, 28-stage coverage, own-state priority, homonym isolation',
  );

  for (final code in ['error_speech_timeout', 'error_no_match', 'no-speech']) {
    check(classifySpeechFailure(code) == SpeechFailure.noSpeech, code);
    check(
      !speechFailureMessage(classifySpeechFailure(code)).contains('network'),
      code,
    );
  }
  check(
    classifySpeechFailure('error_permission') == SpeechFailure.permission,
    'permission',
  );
  check(
    classifySpeechFailure('error_network_timeout') == SpeechFailure.network,
    'network',
  );
  check(
    classifySpeechFailure('error_server') == SpeechFailure.unavailable,
    'service',
  );
  check(
    classifySpeechFailure('unexpected secret/error') == SpeechFailure.other,
    'unknown',
  );
  for (final failure in SpeechFailure.values) {
    check(
      !speechFailureMessage(failure).contains('error_'),
      'No native codes in UI',
    );
  }
  stdout.writeln('PASS F05: speech error classification (pure Dart only)');

  for (final lang in ['en', 'ko', 'ja', 'zh']) {
    final arb =
        jsonDecode(File('lib/l10n/app_$lang.arb').readAsStringSync()) as Map;
    final footer = arb['m423'] as String;
    for (final key in ['m475', 'm247', 'm261']) {
      check(footer.contains(arb[key] as String), '$lang resume path: $key');
    }
    for (final failure in [
      'speechNetwork',
      'speechUnavailable',
      'speechFailed',
      'm103',
    ]) {
      check((arb[failure] as String).isNotEmpty, '$lang/$failure');
    }
    check(
      !(arb['m282'] as String).contains(RegExp('けが|受伤|다치|hurt')),
      '$lang must not equate pain with injury',
    );
  }
  stdout.writeln(
    'PASS F06/L14: four-language resource/actual route-label consistency',
  );

  final corpus =
      jsonDecode(
            File(
              'test/fixtures/translation_regressions.json',
            ).readAsStringSync(),
          )
          as List;
  check(corpus.length == 5, 'Five required translation regressions');
  for (final item in corpus) {
    for (final key in [
      'source',
      'reference',
      'intent',
      'polarity',
      'politeness',
    ]) {
      check((item[key] as String).isNotEmpty, 'Corpus $key');
    }
    check(
      item['deviceStatus'] == 'ANDROID DEVICE QA PENDING',
      'No invented model PASS',
    );
  }
  stdout.writeln(
    'PASS F02 corpus structure only; actual Android translation QUALITY NOT TESTED',
  );
}
