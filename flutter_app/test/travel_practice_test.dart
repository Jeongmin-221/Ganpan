import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/travel/travel_exercise.dart';
import 'package:ganpan/screens/travel_practice_page.dart';
import 'package:ganpan/voice_service.dart';

class PracticeVoice extends VoiceService {
  final calls = <String>[];
  bool available = true;
  int stops = 0;
  @override
  Future<void> say(String text) async {
    calls.add(text);
    status = available
        ? 'Korean voice requested. Tap the same Listen button to stop.'
        : 'Korean voice is unavailable.';
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    stops++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<TravelStore> book() async =>
      TravelStore(await SharedPreferences.getInstance());
  test('meaning generator reuses existing question logic without duplicate translated meanings', () {
    final word = Word(
      'saved:1',
      '커피',
      'Coffee',
      '',
      'Saved translations',
      '커피',
      'Coffee',
    );
    for (final type in TravelExerciseType.values) {
      final q = TravelExercise(word, type, travelBasics);
      expect(q.options.where((v) => v == q.answer).length, 1);
      expect(q.options.toSet().length, q.options.length);
      expect(q.options.length, greaterThan(1));
    }
  });
  test('all 30 basics and saved expressions have matching audio targets and valid answers', () async {
    final s = await book();
    await s.add('차 한 잔 주세요.', 'A cup of tea, please.');
    for (final w in s.cards) {
      for (final type in TravelExerciseType.values) {
        final q = TravelExercise(w, type, s.cards);
        expect(q.options, contains(q.answer));
        expect(
          q.answer,
          type == TravelExerciseType.expression ? w.example : w.en,
        );
      }
    }
  });
  Future<void> mount(
    WidgetTester t,
    TravelStore s,
    PracticeVoice v,
    TravelExerciseType type,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: TravelPracticePage(
          book: s,
          voice: v,
          items: [s.cards.first],
          type: type,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String label) async {
    await t.scrollUntilVisible(
      find.text(label),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await t.pumpAndSettle();
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  testWidgets(
    'correct meaning saves answer once and explicit memorization persists',
    (t) async {
      final s = await book(), v = PracticeVoice();
      final w = s.cards.first;
      await mount(t, s, v, TravelExerciseType.meaning);
      await t.tap(find.text(w.en));
      await t.tap(find.text(w.en));
      await t.pumpAndSettle();
      expect(s.state(w.id)['attempts'], 1);
      expect(s.state(w.id)['correct'], 1);
      expect(s.state(w.id)['learned'], false);
      await tap(t, 'Mark memorized');
      expect((await book()).state(w.id)['learned'], true);
      await tap(t, 'Continue');
      expect(find.text('1 / 1 correct'), findsOneWidget);
    },
  );
  testWidgets('wrong answer enters review and retries only missed expression', (
    t,
  ) async {
    final s = await book(), v = PracticeVoice();
    final w = s.cards.first,
        q = TravelExercise(s.cards.first, TravelExerciseType.meaning, s.cards);
    await mount(t, s, v, TravelExerciseType.meaning);
    await tap(t, q.options.firstWhere((o) => o != q.answer));
    expect(s.state(w.id)['review'], true);
    await tap(t, 'Continue');
    await tap(t, 'Retry missed expressions');
    expect(find.text('1 of 1'), findsOneWidget);
    await tap(t, q.answer);
    await tap(t, 'Continue');
    expect(find.text('1 / 1 correct'), findsOneWidget);
    expect((await book()).state(w.id)['attempts'], 2);
      expect((await book()).state(w.id)['review'], false);
  });
  testWidgets(
    'listening requires actual request or explicit text alternative and never autoshows source',
    (t) async {
      final s = await book(), v = PracticeVoice()..available = false;
      final w = s.cards.first;
      await mount(t, s, v, TravelExerciseType.listening);
      expect(find.text(w.ko), findsNothing);
      expect(
        t
            .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, w.en))
            .onPressed,
        isNull,
      );
      await tap(t, 'Listen in Korean');
      expect(v.calls, [w.ko]);
      expect(find.text(w.ko), findsNothing);
      await tap(t, 'Show text instead of audio');
      expect(find.text(w.ko), findsOneWidget);
      await tap(t, w.en);
      expect(s.state(w.id)['correct'], 1);
    },
  );
  testWidgets(
    'expression practice reveals example audio only after answering',
    (t) async {
      final s = await book(), v = PracticeVoice();
      final w = s.cards.first;
      await mount(t, s, v, TravelExerciseType.expression);
      expect(find.text('Listen to sentence'), findsNothing);
      await tap(t, w.example);
      await tap(t, 'Listen to sentence');
      expect(v.calls.last, w.example);
      final stops = v.stops;
      await tap(t, 'Continue');
      expect(v.stops, greaterThan(stops));
    },
  );
  testWidgets('all travel practice modes fit 320px with double text', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final type in TravelExerciseType.values) {
      final s = await book(), v = PracticeVoice();
      await t.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: TravelPracticePage(
            book: s,
            voice: v,
            items: [s.cards.first],
            type: type,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    }
  });
}
