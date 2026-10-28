import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/screens/collection_page.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/screens/quiz_page.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'translation_test.dart' show FakeEngine;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  for (final locale in ['en', 'ko', 'ja', 'zh']) {
    for (final embedded in [false, true]) {
      testWidgets(
        'F01 $locale embedded=$embedded keeps EditableText through IME/rotation',
        (t) async {
          t.view.devicePixelRatio = 1;
          t.view.physicalSize = const Size(390, 844);
          addTearDown(t.view.resetDevicePixelRatio);
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetViewInsets);
          final voice = ConversationVoice(), engine = FakeEngine();
          final l = await AppLocalizations.delegate.load(Locale(locale));
          final page = InterpreterPage(
            voice: voice,
            engine: engine,
            embedded: embedded,
          );
          await t.pumpWidget(
            MaterialApp(
              locale: Locale(locale),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: embedded ? Scaffold(body: page) : page,
            ),
          );
          await t.pumpAndSettle();
          await t.tap(find.byTooltip(l.cKeyboard));
          await t.pumpAndSettle();
          final field = find.byType(TextField);
          await t.enterText(field, 'reservation Kim');
          final editable = t.state<EditableTextState>(
            find.byType(EditableText),
          );
          final controller = t.widget<TextField>(field).controller!;
          const selection = TextSelection(baseOffset: 4, extentOffset: 9);
          controller.selection = selection;
          for (final metrics in [
            (
              const Size(390, 844),
              440.0,
            ), // Normal -> compact when keyboard opens.
            (const Size(844, 390), 160.0),
            (const Size(390, 844), 0.0),
          ]) {
            t.view.physicalSize = metrics.$1;
            t.view.viewInsets = FakeViewPadding(bottom: metrics.$2);
            await t.pumpAndSettle();
            expect(
              t.state<EditableTextState>(find.byType(EditableText)),
              same(editable),
            );
            expect(controller.text, 'reservation Kim');
            expect(controller.selection, selection);
            expect(t.testTextInput.hasAnyClients, isTrue);
            expect(t.widget<TextField>(field).focusNode!.hasFocus, isTrue);
            expect(t.takeException(), isNull);
          }
          await t.tap(find.byTooltip(l.cCloseKeyboard).last);
          await t.pumpAndSettle();
          await t.tap(find.byTooltip(l.cKeyboard));
          await t.pumpAndSettle();
          expect(
            t.widget<TextField>(field).controller!.text,
            'reservation Kim',
          );
          await t.tap(find.text(l.m335));
          await t.pumpAndSettle();
          expect(engine.requests.single, 'ko:reservation Kim');
          await t.pumpWidget(const SizedBox());
          voice.dispose();
        },
      );
    }
  }
  testWidgets(
    'F06 saved quiz resumes from actual Collection/Free practice; F07 safe footer',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.view.padding = const FakeViewPadding(bottom: 48);
      t.view.viewPadding = const FakeViewPadding(bottom: 48);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetPadding);
      addTearDown(t.view.resetViewPadding);
      final store = LearningStore(await SharedPreferences.getInstance());
      final voice = ConversationVoice();
      for (final card in signCards.take(3)) {
        await store.mark(card.id, 'known');
      }
      final quiz = await store.beginQuiz(
        signCards.take(3).toList(),
        'QA session',
      );
      await store.answerQuiz(quiz.id, quiz.ids.first);
      await store.nextQuiz(quiz.id);
      final savedAnswer = quiz.answers.first;
      final l = await AppLocalizations.delegate.load(const Locale('zh'));
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('zh'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(1.8)),
            child: child!,
          ),
          home: Scaffold(
            body: CollectionPage(store: store, voice: voice),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.ensureVisible(find.text(l.m247));
      await t.tap(find.text(l.m247));
      await t.pumpAndSettle();
      for (var visit = 0; visit < 2; visit++) {
        await t.scrollUntilVisible(
          find.text('QA session'),
          120,
          scrollable: find.byType(Scrollable).first,
        );
        await t.tap(find.text('QA session'));
        await t.pumpAndSettle();
        expect(t.widget<QuizPage>(find.byType(QuizPage)).sessionId, quiz.id);
        expect(quiz.index, 1);
        expect(quiz.answers.first, savedAnswer);
        await t.drag(find.byType(ListView).last, const Offset(0, -2500));
        await t.pumpAndSettle();
        final footer = find.text(l.m423);
        expect(t.getRect(footer).bottom, lessThanOrEqualTo(844 - 48));
        expect(t.takeException(), isNull);
        await t.tap(find.byType(BackButton));
        await t.pumpAndSettle();
      }
      await t.pumpWidget(const SizedBox());
      voice.dispose();
      store.dispose();
    },
  );
}
