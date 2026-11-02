import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traversation_model_lab/lab_types.dart';
import 'package:traversation_model_lab/translation_adapters.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('google_mlkit_on_device_translator');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  test('unprepared run never implicitly downloads; same-direction requests retain client', () async {
    var ready = false;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'nlp#manageLanguageModelModels') {
        return ready;
      }
      if (call.method == 'nlp#startLanguageTranslator') {
        return 'TEST FIXTURE: NOT A QUALITY RESULT';
      }
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final engine = MlKitLabEngine();
    await expectLater(
      engine.translate('original', fromKorean: false, progress: (_) {}),
      throwsStateError,
    );
    expect(
      calls.any((c) => c.method == 'nlp#startLanguageTranslator'),
      isFalse,
    );
    ready = true;
    await engine.translate(
      'I have a reservation under Kim.',
      fromKorean: false,
      progress: (_) {},
    );
    expect(engine.lastWarm, false);
    await engine.translate(
      'I have a reservation under Kim.',
      fromKorean: false,
      progress: (_) {},
    );
    expect(engine.lastWarm, true);
    final starts = calls
        .where((c) => c.method == 'nlp#startLanguageTranslator')
        .toList();
    expect(starts[0].arguments['id'], starts[1].arguments['id']);
    expect(starts[0].arguments['text'], 'I have a reservation under Kim.');
    expect(starts[0].arguments['source'], 'en');
    expect(starts[0].arguments['target'], 'ko');
    await engine.unload();
    expect(calls.last.method, 'nlp#closeLanguageTranslator');
  });
  test('translation instruction preserves source, target language and no system history', () {
    const text = 'My bag is under the table.\nPlease keep the negation.';
    expect(hyMt2Prompt(text, false), endsWith(text));
    expect(hyMt2Prompt(text, false), contains('into Korean'));
    expect(hyMt2Prompt('포장해 주세요.', true), contains('into English'));
  });
}
