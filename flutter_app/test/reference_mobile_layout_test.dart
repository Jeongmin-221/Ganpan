import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/reference/reference_home.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/theme/app_theme.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/widgets/emergency_access.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  @override
  Future<void> stop() async {}
}

// Inject presentation boundary values without changing production storage/data.
class _Counts extends LearningStore {
  final int count, dueCount;
  _Counts(super.prefs, this.count, this.dueCount);
  @override
  int get todayCount => count;
  @override
  List<Word> get dueCards => List.filled(dueCount, allCards.first);
}

class _Engine implements TranslationEngine {
  final calls = <(String, bool)>[];
  @override
  bool get supported => true;
  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async {
    calls.add((text, fromKorean));
    return '역은 어디에 있나요?'; // Layout/transport fixture, not model quality.
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['Plus Jakarta Sans', 'Noto Sans KR']) {
      final loader = FontLoader(family);
      final file = family == 'Plus Jakarta Sans'
          ? 'PlusJakartaSans'
          : 'NotoSansKR';
      for (final weight in [400, 600, 700, 800]) {
        loader.addFont(rootBundle.load('assets/reference/$file-$weight.ttf'));
      }
      await loader.load();
    }
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ganpan.reading.position.v1':
          '{"categoryId":"restaurant","step":0,"signId":null,"offset":0.0}',
      'ganpan.interpreter.autoTts.v1': false,
    });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => 1,
        );
  });

  void viewport(WidgetTester t, double width) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, width * 13 / 6);
    t.view.padding = const FakeViewPadding(top: 24, bottom: 24);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetPadding);
    addTearDown(t.view.resetViewInsets);
  }

  Future<void> show(
    WidgetTester t,
    Widget child, {
    double scale = 1,
    Locale locale = const Locale('en'),
    VoidCallback? sos,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: ganpanTheme(),
        locale: locale,
        supportedLocales: uiLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: EmergencyAccess(open: sos ?? () async {}, child: child!),
        ),
        home: child,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester t, Finder target) async {
    if (target.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        target,
        80,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await t.pumpAndSettle();
  }

  void target48(WidgetTester t, Finder target) {
    final hit = t.getSize(target);
    final ax = t.getSemantics(target).rect.size;
    expect(hit.width, greaterThanOrEqualTo(48));
    expect(hit.height, greaterThanOrEqualTo(48));
    expect(ax.width, greaterThanOrEqualTo(48));
    expect(ax.height, greaterThanOrEqualTo(48));
  }

  void intactValue(WidgetTester t, String key, String expected) {
    final rich = find.descendant(
      of: find.byKey(ValueKey(key)),
      matching: find.byType(RichText),
      matchRoot: true,
    );
    final paragraph = t.renderObject<RenderParagraph>(rich);
    expect(paragraph.text.toPlainText(), expected);
    expect(paragraph.maxLines, 1);
    expect(paragraph.softWrap, false);
    expect(paragraph.didExceedMaxLines, false);
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: expected.length),
    );
    expect(boxes, isNotEmpty);
    for (final box in boxes) {
      expect(box.left, greaterThanOrEqualTo(-.01));
      expect(box.right, lessThanOrEqualTo(paragraph.size.width + .5));
    }
  }

  testWidgets(
    'D11 home values, single-line tabs and full semantics at four sizes',
    (t) async {
      viewport(t, 384);
      final prefs = await SharedPreferences.getInstance();
      final voice = _Voice();
      addTearDown(voice.dispose);
      final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
      // Representative matrix, plus the requested quantity boundaries and JA/KO.
      for (final sample in [
        (384.0, 1.0, 0, 36, const Locale('en')),
        (384.0, 1.0, 10, 100, const Locale('en')),
        (384.0, 2.0, 9, 100, const Locale('en')),
        (320.0, 1.0, 10, 36, const Locale('en')),
        (320.0, 2.0, 0, 100, const Locale('en')),
        (320.0, 2.0, 9, 36, const Locale('ja', 'JP')),
        (320.0, 2.0, 10, 100, const Locale('ko', 'KR')),
      ]) {
        t.view.physicalSize = Size(sample.$1, sample.$1 * 13 / 6);
        final store = _Counts(prefs, sample.$3, sample.$4);
        await show(
          t,
          ReferenceHome(store: store, voice: voice),
          scale: sample.$2,
          locale: sample.$5,
        );
        for (var i = 0; i < 5; i++) {
          final tab = find.byKey(ValueKey('reference-tab-$i'));
          target48(t, tab);
          final text = t.widget<Text>(
            find.descendant(of: tab, matching: find.byType(Text)),
          );
          expect(text.maxLines, 1);
          expect(text.softWrap, false);
          expect(t.getSemantics(tab).label, text.data);
          expect(
            MediaQuery.textScalerOf(t.element(tab)).scale(11),
            11 * sample.$2,
          );
        }
        final goal = find.byKey(const ValueKey('home-goal-value'));
        final review = find.byKey(const ValueKey('home-review-value'));
        await t.scrollUntilVisible(
          review,
          120,
          scrollable: find
              .descendant(
                of: find.byKey(const PageStorageKey('reference-home')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.pumpAndSettle();
        intactValue(t, 'home-goal-value', '${sample.$3}/10');
        intactValue(t, 'home-review-value', '${sample.$4}');
        debugPrint(
          'D11 ${sample.$1}dp scale=${sample.$2} ${sample.$5}: '
          '${sample.$3}/10 and ${sample.$4} intact; '
          'tabs=${[for (var i = 0; i < 5; i++) t.getSize(find.byKey(ValueKey('reference-tab-$i'))).width.toStringAsFixed(1)]}',
        );
        if (sample.$1 == 384 && sample.$2 == 1) {
          expect(
            (t.getRect(goal).center.dy - t.getRect(review).center.dy).abs(),
            lessThan(2),
          );
        } else {
          expect(t.getRect(review).top, greaterThan(t.getRect(goal).bottom));
        }
        // The five existing destinations and selected semantics remain usable.
        for (final i in [0, 1, 3, 4, 2]) {
          final tab = find.byKey(ValueKey('reference-tab-$i'));
          await t.tap(tab);
          await t.pumpAndSettle();
          expect(
            t
                .getSemantics(tab)
                .getSemanticsData()
                .flagsCollection
                .isSelected
                .toBoolOrNull(),
            true,
          );
        }
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox.shrink());
        await t.pumpAndSettle();
        store.dispose();
      }
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
    },
  );

  testWidgets(
    'D08 actual header/language/speed hit and semantic bounds, edge taps',
    (t) async {
      viewport(t, 320);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs), voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      var emergencies = 0;
      for (final width in [320.0, 384.0]) {
        t.view.physicalSize = Size(width, width * 13 / 6);
        await show(
          t,
          ReferenceHome(store: store, voice: voice),
          sos: () async {
            emergencies++;
          },
        );
        final sos = find.byKey(const ValueKey('reference-sos'));
        final language = find.byKey(const ValueKey('home-language'));
        target48(t, sos);
        target48(t, language);
        final sosSize = t.getSize(sos), languageSize = t.getSize(language);
        expect(t.getRect(language).overlaps(t.getRect(sos)), false);
        await t.tapAt(t.getRect(sos).centerLeft + const Offset(1, 0));
        await t.pumpAndSettle();
        expect(emergencies, width == 320 ? 1 : 2);
        await t.tapAt(t.getRect(language).centerLeft + const Offset(1, 0));
        await t.pumpAndSettle();
        final speeds = [
          '0.75×',
          '1.0×',
          '1.25×',
        ].map(find.bySemanticsLabel).toList();
        await reveal(t, speeds.last);
        for (var i = 0; i < speeds.length; i++) {
          target48(t, speeds[i]);
          if (i > 0) {
            expect(
              t.getRect(speeds[i - 1]).overlaps(t.getRect(speeds[i])),
              false,
            );
          }
          await t.tapAt(t.getRect(speeds[i]).bottomCenter - const Offset(0, 1));
          await t.pumpAndSettle();
          expect(store.settings['speed'], [.315, .42, .525][i]);
        }
        final speedSize = t.getSize(speeds.first);
        await t.tap(find.byKey(const ValueKey('reference-tab-2')));
        await t.pumpAndSettle();
        final tool = find.byKey(const ValueKey('home-interpreter'));
        await reveal(t, tool);
        await t.tap(tool);
        await t.pumpAndSettle();
        final back = find.bySemanticsLabel('Back');
        target48(t, back);
        debugPrint(
          'D08 ${width}dp: back hit=${t.getSize(back)} AX=${t.getSemantics(back).rect.size}; '
          'SOS=$sosSize; language=$languageSize; speed=$speedSize',
        );
        await t.tapAt(t.getRect(back).centerLeft + const Offset(1, 0));
        await t.pumpAndSettle();
        expect(find.byType(ReferenceTranslator), findsNothing);
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'D14 four layouts and narrow large-text IME keep draft/caret/send visible',
    (t) async {
      viewport(t, 384);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs), voice = _Voice(), engine = _Engine();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
      for (final sample in [
        (384.0, 1.0),
        (384.0, 2.0),
        (320.0, 1.0),
        (320.0, 2.0),
      ]) {
        t.view.physicalSize = Size(sample.$1, sample.$1 * 13 / 6);
        await show(
          t,
          ReferenceTranslator(store: store, voice: voice, engine: engine),
          scale: sample.$2,
        );
        final input = find.byKey(const ValueKey('translator-input'));
        final send = find.byKey(const ValueKey('translator-send'));
        target48(t, send);
        expect(
          t.getRect(send).bottom,
          lessThanOrEqualTo(t.view.physicalSize.height - 24),
        );
        expect(t.takeException(), isNull);
        if (sample != (320.0, 2.0)) continue;
        await t.showKeyboard(input);
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.enterText(
          input,
          List.filled(20, 'Where is the station? ').join(),
        );
        await t.pumpAndSettle();
        final draft = t.widget<TextField>(input).controller!.text;
        final keyboardTop = t.view.physicalSize.height - 300;
        final editable = t
            .state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
        final caret = editable
            .getLocalRectForCaret(editable.selection!.extent)
            .shift(editable.localToGlobal(Offset.zero));
        final field = t.getRect(input);
        expect(caret.bottom, lessThanOrEqualTo(keyboardTop));
        expect(field.inflate(1).contains(caret.center), true);
        expect(t.getRect(send).bottom, lessThanOrEqualTo(keyboardTop));
        expect(field.bottom, lessThanOrEqualTo(keyboardTop));
        // Auxiliary controls remain scroll-reachable, not deleted in compact mode.
        await reveal(t, find.byKey(const ValueKey('translator-mic-ko')));
        target48(t, find.byKey(const ValueKey('translator-mic-ko')));
        expect(t.getRect(send).bottom, lessThanOrEqualTo(keyboardTop));
        debugPrint(
          'D14 320dp scale=2 IME=300: keyboardTop=$keyboardTop '
          'input=$field caret=$caret send=${t.getRect(send)}',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        expect(t.widget<TextField>(input).controller!.text, draft);
        expect(
          t.getRect(find.byKey(const ValueKey('translator-mic-ko'))).top,
          greaterThan(t.getRect(input).bottom),
        );
        await t.showKeyboard(input);
        t.view.viewInsets = const FakeViewPadding(bottom: 300);
        await t.enterText(input, 'Where is the station?');
        await t.pumpAndSettle();
        await t.tap(send);
        await t.pumpAndSettle();
        expect(engine.calls, [('Where is the station?', false)]);
        expect(t.widget<TextField>(input).controller!.text, isEmpty);
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        await reveal(t, find.text('역은 어디에 있나요?'));
        expect(find.text('Where is the station?'), findsOneWidget);
        expect(t.takeException(), isNull);
      }
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
    },
  );
}
