import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'support/travel_navigation.dart';

class _Storage extends InMemorySharedPreferencesStore {
  _Storage() : super.empty();
  bool reject = false;
  @override
  Future<bool> setValue(String type, String key, Object value) async =>
      reject ? false : super.setValue(type, key, value);
}

// A controllable transport contract, never evidence of real model inference.
class _PendingEngine implements ManagedTranslationEngine {
  final requests = <(String, bool)>[];
  final outputs = <Completer<TranslationResult>>[];
  int cancellations = 0;
  @override
  bool get supported => true;
  @override
  TranslationOrigin get origin => TranslationOrigin.device;
  @override
  Future<TranslationResult> translateResult(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) {
    requests.add((text, fromKorean));
    final result = Completer<TranslationResult>();
    outputs.add(result);
    return result.future;
  }

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async => (await translateResult(
    text,
    fromKorean: fromKorean,
    progress: progress,
  )).translated;
  void finish(int index, String output) => outputs[index].complete(
    TranslationResult(
      requests[index].$1,
      output,
      requests[index].$2,
      engine: 'qa-contract',
    ),
  );
  @override
  void cancel() => cancellations++;
  @override
  void dispose() {
    for (final output in outputs) {
      if (!output.isCompleted) {
        output.completeError(
          const TranslationFailure(TranslationFailureCode.cancelled),
        );
      }
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ganpan.interpreter.autoTts.v1': false,
    });
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => call.method == 'getVoices'
          ? []
          : call.method == 'isLanguageAvailable'
          ? true
          : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  test('deleting one saved ID serializes with other saves and preserves unrelated records and provenance', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LearningStore.currentKey, 'learning-untouched');
    await prefs.setString('ganpan.path.v1', 'stages-untouched');
    final book = TravelStore(prefs), other = TravelStore(prefs);
    await book.add('삭제할 표현', 'Remove me');
    final removed = book.saved.single.id;
    await book.mark(removed, learned: true, review: false);
    final results = await Future.wait([
      book.removeSaved(removed),
      other.add('남길 표현', 'Keep me', engine: 'hy-c', origin: 'device'),
    ]);
    expect(results, [true, PhraseSave.saved]);
    final restored = TravelStore(prefs);
    expect(restored.saved.single.ko, '남길 표현');
    expect(restored.saved.single.engine, 'hy-c');
    expect(restored.states, isNot(contains(removed)));
    final raw = prefs.getString(TravelStore.key);
    expect(await restored.removeSaved('coffee'), false);
    expect(await restored.removeSaved('saved:missing'), false);
    expect(prefs.getString(TravelStore.key), raw);
    expect(prefs.getString(LearningStore.currentKey), 'learning-untouched');
    expect(prefs.getString('ganpan.path.v1'), 'stages-untouched');
    for (final store in [book, other, restored]) {
      store.dispose();
    }
  });

  test(
    'a rejected deletion restores phrase, metadata, marks and durable storage',
    () async {
      final platform = _Storage();
      SharedPreferencesStorePlatform.instance = platform;
      final prefs = await SharedPreferences.getInstance();
      final book = TravelStore(prefs);
      await book.add(
        '보존할 표현',
        'Keep on failure',
        engine: 'hy-c',
        origin: 'device',
      );
      final original = book.saved.single.toJson(), id = book.saved.single.id;
      await book.mark(id, learned: true, review: false);
      final raw = prefs.getString(TravelStore.key);
      platform.reject = true;
      expect(await book.removeSaved(id), false);
      expect(book.saved.single.toJson(), original);
      expect(book.state(id)['learned'], true);
      expect(prefs.getString(TravelStore.key), raw);
      expect(book.warning, isNotNull);
      book.dispose();
    },
  );

  testWidgets(
    'saved deletion requires confirmation, cancellation preserves data and reentry retains only the other phrase',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final seed = TravelStore(prefs);
      await seed.add(
        '남길 문장',
        'Keep this sentence',
        engine: 'hy-c',
        origin: 'device',
      );
      final kept = seed.saved.single.toJson();
      await seed.add('지울 문장', 'Remove this sentence');
      final removeId = seed.saved.first.id;
      seed.dispose();
      final store = LearningStore(prefs);
      await store.mark('coffee', 'known');
      final learning = prefs.getString(LearningStore.currentKey);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, mainTab(1));
      await tapVisible(t, find.byKey(const ValueKey('words-saved')));
      final raw = prefs.getString(TravelStore.key);
      final button = find.byKey(ValueKey('delete-saved-$removeId'));
      await tapVisible(t, button);
      await tapVisible(t, find.widgetWithText(TextButton, 'Cancel'));
      expect(prefs.getString(TravelStore.key), raw);
      await tapVisible(t, button);
      await tapVisible(t, find.widgetWithText(FilledButton, 'Delete'));
      expect(find.text('지울 문장'), findsNothing);
      await tapVisible(t, mainTab(2));
      await tapVisible(t, mainTab(1));
      expect(find.text('남길 문장'), findsOneWidget);
      final restored = TravelStore(prefs);
      expect(restored.saved.single.toJson(), kept);
      expect(prefs.getString(LearningStore.currentKey), learning);
      restored.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      store.dispose();
    },
  );

  testWidgets(
    'real translator stop action rejects late output and cannot restore an old draft over a newer result',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs),
          engine = _PendingEngine(),
          voice = ConversationVoice();
      String? copied;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = call.arguments['text'] as String;
            }
            return null;
          });
      await t.pumpWidget(
        MaterialApp(
          home: ReferenceTranslator(store: store, voice: voice, engine: engine),
        ),
      );
      await t.pumpAndSettle();
      final input = find.byKey(const ValueKey('translator-input'));
      final send = find.byKey(const ValueKey('translator-send'));
      await t.enterText(input, 'Older request');
      await t.tap(send);
      await t.pump(const Duration(milliseconds: 20));
      expect(engine.requests, [('Older request', false)]);
      expect(t.widget<RButton>(send).label, 'Cancel translation');
      // Cancel is armed shortly after sending so a double tap cannot cancel.
      await t.pump(const Duration(milliseconds: 800));
      await t.tap(send);
      await t.pump();
      expect(engine.cancellations, 1);
      await t.enterText(input, 'Newer request');
      await t.tap(send);
      await t.pump(const Duration(milliseconds: 20));
      expect(engine.requests.length, 2);
      engine.finish(1, '새 번역 결과');
      await t.pumpAndSettle();
      engine.finish(0, 'STALE OUTPUT');
      await t.pumpAndSettle();
      expect(t.widget<TextField>(input).controller!.text, isEmpty);
      expect(find.text('STALE OUTPUT'), findsNothing);
      await revealCurrent(t, find.text('새 번역 결과'));
      await tapVisible(t, find.bySemanticsLabel('Copy'));
      expect(copied, '새 번역 결과');
      await tapVisible(t, find.bySemanticsLabel('Save phrase'));
      final saved = TravelStore(prefs);
      expect(saved.saved.single.ko, '새 번역 결과');
      expect(saved.saved.single.engine, 'qa-contract');
      expect(voice.readings, isEmpty);
      saved.dispose();
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      engine.dispose();
      voice.dispose();
      store.dispose();
    },
  );

  testWidgets(
    'saved deletion confirmation stays reachable at 320px and 2x in all six languages',
    (t) async {
      t.view.physicalSize = const Size(320, 740);
      t.view.devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      for (final locale in uiLocales) {
        SharedPreferences.setMockInitialValues({
          LocaleController.key: localeId(locale),
        });
        final prefs = await SharedPreferences.getInstance();
        final book = TravelStore(prefs);
        await book.add(
          '확인 없이 삭제하면 안 되는 표현',
          'A phrase requiring confirmation before deletion',
        );
        final id = book.saved.single.id,
            before = prefs.getString(TravelStore.key);
        final store = LearningStore(prefs);
        await t.pumpWidget(GanpanApp(key: UniqueKey(), store: store));
        await t.pumpAndSettle();
        await tapVisible(t, mainTab(1));
        await tapVisible(t, find.byKey(const ValueKey('words-saved')));
        await tapVisible(t, find.byKey(ValueKey('delete-saved-$id')));
        final cancel = find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(TextButton),
        );
        expect(cancel, findsOneWidget);
        expect(t.getRect(cancel).bottom, lessThanOrEqualTo(740));
        expect(t.takeException(), isNull, reason: localeId(locale));
        await tapVisible(t, cancel);
        expect(prefs.getString(TravelStore.key), before);
        await t.pumpWidget(const SizedBox());
        await t.pumpAndSettle();
        book.dispose();
        store.dispose();
      }
    },
  );

  testWidgets(
    'saved shortcut keeps the home route when its snackbar survives translator exit',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      for (final leaveFirst in [false, true]) {
        await tapVisible(t, mainTab(2));
        await tapVisible(t, find.byKey(const ValueKey('home-interpreter')));
        final translator = find.byType(ReferenceTranslator);
        final openSaved = t
            .widget<ReferenceTranslator>(translator)
            .onShowSaved!;
        ScaffoldMessenger.of(t.element(translator)).showSnackBar(
          SnackBar(
            content: const Text('Saved QA phrase'),
            action: SnackBarAction(
              label: 'View saved QA',
              onPressed: openSaved,
            ),
          ),
        );
        await t.pumpAndSettle();
        if (leaveFirst) {
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
        }
        await tapVisible(t, find.text('View saved QA'));
        expect(mainTab(2), findsOneWidget);
        expect(selectedMainTab(t), 1);
        expect(find.byKey(const ValueKey('words-saved')), findsOneWidget);
        expect(t.takeException(), isNull);
      }
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      store.dispose();
    },
  );

  testWidgets(
    'leaving translator cancels its operation and late completion stays off the next route',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs),
          engine = _PendingEngine(),
          voice = ConversationVoice();
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ReferenceTranslator(
                      store: store,
                      voice: voice,
                      engine: engine,
                    ),
                  ),
                ),
                child: const Text('Open translator'),
              ),
            ),
          ),
        ),
      );
      await tapVisible(t, find.text('Open translator'));
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        'Exit before generation ends',
      );
      await t.tap(find.byKey(const ValueKey('translator-send')));
      await t.pump(const Duration(milliseconds: 20));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(engine.cancellations, 1);
      engine.finish(0, 'LATE AFTER EXIT');
      await t.pumpAndSettle();
      expect(find.text('Open translator'), findsOneWidget);
      expect(find.text('LATE AFTER EXIT'), findsNothing);
      expect(voice.readings, isEmpty);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      engine.dispose();
      voice.dispose();
      store.dispose();
    },
  );
}
