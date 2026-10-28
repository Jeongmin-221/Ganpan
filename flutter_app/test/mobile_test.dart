import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/data/decks.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/screens/photo_lesson.dart';
import 'package:ganpan/screens/settings_panel.dart';
import 'package:ganpan/widgets/sign_photo.dart';

class QuietVoice extends VoiceService {
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => call.method == 'isLanguageAvailable' ? true : 1,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugin.csdcorp.com/speech_to_text'),
          (call) async => false,
        );
  });
  Future<LearningStore> store() async =>
      LearningStore(await SharedPreferences.getInstance());
  test(
    'TTS same-text repeat stops instead of speaking twice; rate is forwarded',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            call,
          ) async {
            calls.add(call);
            return call.method == 'isLanguageAvailable' ? true : 1;
          });
      final v = VoiceService()..rate = .3;
      await v.say('커피');
      await v.say('커피');
      expect(calls.where((c) => c.method == 'speak').length, 1);
      expect(v.speaking, false);
      expect(
        calls.any((c) => c.method == 'setSpeechRate' && c.arguments == .3),
        true,
      );
    },
  );
  test(
    'stop cancels a pending TTS preparation and does not start stale speech',
    () async {
      final pending = Completer<bool>();
      var speaks = 0;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            c,
          ) async {
            if (c.method == 'isLanguageAvailable') return pending.future;
            if (c.method == 'speak') speaks++;
            return 1;
          });
      final v = VoiceService();
      final request = v.say('커피');
      await Future<void>.delayed(Duration.zero);
      await v.stop();
      pending.complete(true);
      await request;
      expect(speaks, 0);
      expect(v.busy, false);
      expect(v.speaking, false);
    },
  );
  test('TTS plugin exceptions produce a user message', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          c,
        ) async {
          throw PlatformException(code: 'unavailable');
        });
    final v = VoiceService();
    await v.say('커피');
    expect(v.status, contains('unavailable'));
    expect(v.busy, false);
  });
  testWidgets(
    'settings roman goal interests and speed survive store recreation',
    (tester) async {
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SettingsPanel(store: s, voice: QuietVoice()),
            ),
          ),
        ),
      );
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      await s.setSetting('speed', .3);
      await s.setSetting('goal', 5);
      await s.setSetting('interests', ['Cafe']);
      final restored = await store();
      expect(restored.settings['roman'], false);
      expect(restored.settings['speed'], .3);
      expect(restored.settings['goal'], 5);
      expect(restored.settings['interests'], ['Cafe']);
    },
  );
  testWidgets(
    'reset cancel retains data and confirmed reset keeps backup and preferences',
    (tester) async {
      final s = await store();
      await s.mark('coffee', 'known');
      await s.setSetting('roman', false);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SettingsPanel(store: s, voice: QuietVoice()),
            ),
          ),
        ),
      );
      await tester.scrollUntilVisible(find.text('Reset learning data'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset learning data'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(s.known, 1);
      await tester.tap(find.text('Reset learning data'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FilledButton, 'Reset learning data'),
      );
      await tester.pumpAndSettle();
      expect(s.known, 0);
      expect(s.settings['roman'], false);
      expect(s.prefs.getKeys().any((k) => k.contains('.backup.')), true);
    },
  );
  testWidgets('all deck and photo screens fit 320px and enlarged text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = await store();
    for (final scale in [1.0, 1.5]) {
      await tester.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: SignDeckPage(store: s, voice: QuietVoice(), deck: signDecks[1]),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: PhotoLesson(
            key: ValueKey(scale),
            store: s,
            voice: QuietVoice(),
            items: signCards.take(2).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reveal meaning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reveal meaning'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(const SizedBox());
  });
  testWidgets('image error keeps the Korean phrase available', (tester) async {
    const card = Word(
      'missing',
      '커피',
      'Coffee',
      'keopi',
      'Cafe',
      '커피 주세요.',
      'Coffee please.',
      image: 'assets/missing.jpg',
    );
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SignPhoto(card: card)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Photo unavailable'), findsOneWidget);
    expect(find.text('커피'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'deck learning completion and last-card undo keep progress consistent',
    (tester) async {
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          home: PhotoLesson(
            store: s,
            voice: QuietVoice(),
            items: [signCards.first],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('learning-card')),
        const Offset(180, 0),
      );
      await tester.pumpAndSettle();
      expect(find.text('Lesson complete'), findsOneWidget);
      expect(s.known, 1);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      expect(s.known, 0);
      expect(s.unfinished.length, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets('home offers resume and restored lesson opens at saved card', (
    tester,
  ) async {
    final s = await store();
    final session = await s.begin(signCards.take(2).toList(), 'Cafe');
    await s.judgeSession(session.id, 'known');
    final restored = await store();
    await tester.pumpWidget(GanpanApp(store: restored));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Signs',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Free practice decks'),
    );
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Free practice decks'),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Free practice decks'),
      150,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('collection-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Free practice decks'));
    await tester.pumpAndSettle();
    expect(find.text('Cafe'), findsOneWidget);
    await tester.tap(find.text('Cafe'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 2'), findsOneWidget);
    expect(find.text('ポ장'), findsNothing);
    expect(find.text('포장'), findsWidgets);
  });
  testWidgets('app background stops voice resources and leaves session saved', (
    tester,
  ) async {
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          c,
        ) async {
          calls.add(c.method);
          return 1;
        });
    final s = await store();
    final session = await s.begin(signCards, 'City');
    await tester.pumpWidget(GanpanApp(store: s));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    expect(calls, contains('stop'));
    expect((await store()).sessions[session.id]!.index, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });
  testWidgets('home categories and settings fit enlarged system text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = await store();
    await s.setSetting('onboarded', true);
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c)
              .copyWith(textScaler: const TextScaler.linear(1.5)),
          child: child!,
        ),
        home: SignHome(store: s),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Learn',
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('learn-category-restaurant')),
      findsOneWidget,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Settings',
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('full ten-card lesson completes and returns to root home', (
    tester,
  ) async {
    final s = await store();
    await s.setSetting('onboarded', true);
    await tester.pumpWidget(GanpanApp(store: s));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Signs',
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(OutlinedButton, 'Free practice decks'),
    );
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'Free practice decks'),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Free practice decks'),
      120,
      scrollable: find
          .descendant(
            of: find.byKey(const PageStorageKey('collection-scroll')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Free practice decks'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('deck-city')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('deck-city')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start 10-card lesson'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 10; i++) {
      await tester.scrollUntilVisible(find.text('Reveal meaning'), 100);
      await Scrollable.ensureVisible(
        tester.element(find.text('Reveal meaning')),
        alignment: .4,
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Reveal meaning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reveal meaning'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(i.isEven ? 'I know' : 'Review again'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Lesson complete'), findsOneWidget);
    expect(s.events.length, 10);
    expect(s.known, 5);
    expect(s.review.length, 5);
    expect(s.unfinished, isEmpty);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.byType(SignHome), findsOneWidget);
    expect(find.text('Signs'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
  testWidgets('save and exit from nested deck returns home and offers resume', (
    tester,
  ) async {
    final s = await store();
    await s.setSetting('onboarded', true);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SignDeckPage(
                    store: s,
                    voice: QuietVoice(),
                    deck: signDecks[1],
                  ),
                ),
              ),
              child: const Text('Root home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Root home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start 2-card lesson'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Save and exit'));
    await tester.pumpAndSettle();
    expect(find.text('Root home'), findsOneWidget);
    expect(s.unfinished.length, 1);
  });
  testWidgets(
    'a new judgment near old Undo expiry gets a fresh five-second window',
    (tester) async {
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          home: PhotoLesson(
            store: s,
            voice: QuietVoice(),
            items: signCards.take(3).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(milliseconds: 4500));
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.text('2 of 3'), findsOneWidget);
      expect(s.events.length, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
