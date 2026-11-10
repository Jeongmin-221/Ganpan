import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/data/expanded_content.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/hy_c_translation_engine.dart';
import 'package:ganpan/translation/hy_terminology.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'hy_c_integration_test.dart' show ExistingHyModel, RecordingHyRuntime;
import 'travel_store_test.dart' show RejectingPreferences;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('all 40 original entries and original photo bytes remain unchanged', () {
    final fixture = jsonDecode(
      File('test/fixtures/legacy_content_snapshot.json').readAsStringSync(),
    ) as Map;
    final entries = [...travelCatalog.vocabulary, ...travelCatalog.signs];
    for (final row in (fixture['items'] as List).cast<Map>()) {
      final word = entries.singleWhere((w) => w.id == row['id']);
      expect({
        'id': word.id,
        'ko': word.ko,
        'en': word.en,
        'roman': word.roman,
        'category': word.category,
        'example': word.example,
        'translation': word.translation,
      }, row);
    }
    for (final row in (fixture['photos'] as List).cast<Map>()) {
      expect(
        sha256
            .convert(File(row['path'] as String).readAsBytesSync())
            .toString(),
        row['sha256'],
      );
    }
  });

  test('eight shared categories have balanced signs, vocabulary and situational dialogues', () {
    expect(travelCategories.map((c) => c.id), [
      'restaurant',
      'cafe',
      'transport',
      'shopping',
      'stay',
      'directions',
      'sightseeing',
      'everyday',
    ]);
    // 113 earlier words plus 41 place words of the sign curriculum.
    expect(travelCatalog.vocabulary, hasLength(154));
    expect(travelCatalog.signs, hasLength(68));
    // 24 earlier dialogues plus 28 card conversations.
    expect(travelDialogues, hasLength(52));
    final ids = [
      ...travelCatalog.vocabulary,
      ...travelCatalog.signs,
    ].map((w) => w.id);
    expect(ids.toSet(), hasLength(ids.length));
    for (final c in travelCategories) {
      expect(
        travelCatalog.signsFor(c.id).length,
        inInclusiveRange(8, 12),
        reason: c.id,
      );
      expect(
        travelCatalog.wordsFor(c.id).length,
        inInclusiveRange(12, 32),
        reason: c.id,
      );
      for (final sign in travelCatalog.signsFor(c.id)) {
        expect(
          travelCatalog
              .relatedWordsForSign(sign.id)
              .any((word) => travelCatalog.contains(c.id, word.id)),
          isTrue,
          reason:
              '${c.id} -> ${sign.id} must lead to related words in that category',
        );
      }
      final dialogues = travelCatalog.dialoguesFor(c.id);
      expect(dialogues.length, greaterThanOrEqualTo(3));
      for (final d in dialogues) {
        expect(d.lines.length, inInclusiveRange(2, 4));
        expect(
          d.lines.map((l) => l.speaker).toSet().length,
          greaterThanOrEqualTo(2),
        );
        for (final line in d.lines) {
          expect(travelCatalog.lineText(line).trim(), isNotEmpty);
          expect(travelCatalog.lineMeaning(line).trim(), isNotEmpty);
        }
      }
    }
  });

  test('every sign has resolvable related vocabulary in at least one shared category', () {
    for (final sign in travelCatalog.signs) {
      final related = travelCatalog.relatedWordsForSign(sign.id);
      expect(related, isNotEmpty, reason: sign.id);
      expect(related.map((w) => w.id).toSet(), hasLength(related.length));
      for (final word in related) {
        expect(travelCatalog.word(word.id), same(word));
        expect(
          travelMemberships[sign.id]!.any(
            (c) => travelCatalog.contains(c, word.id),
          ),
          isTrue,
          reason: '${sign.id} -> ${word.id}',
        );
      }
    }
    expect(
      travelCatalog.relatedWordsForSign('sign:pharmacy').map((w) => w.ko),
      containsAll(['약', '처방전', '감기', '두통', '약사']),
    );
  });

  test(
    'all ID-based meanings and dialogue fields exist in all six locales',
    () async {
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final entry in contentMessageKeys.entries) {
          for (final key in entry.value.values) {
            expect(
              translateKey(l, key).trim(),
              isNotEmpty,
              reason: '${localeId(locale)} $key',
            );
            expect(
              translateKey(l, key),
              isNot('Content unavailable'),
              reason: key,
            );
          }
        }
      }
      final tw = await AppLocalizations.delegate.load(uiLocales[4]);
      final hk = await AppLocalizations.delegate.load(uiLocales[5]);
      final regional = expandedVocabulary.where(
        (w) =>
            translateKey(tw, contentMessageKeys[w.id]!['meaning']!) !=
            translateKey(hk, contentMessageKeys[w.id]!['meaning']!),
      );
      expect(regional.length, greaterThanOrEqualTo(10));
    },
  );

  test(
    '58 original offline illustrations match Korean labels, sizes and hashes',
    () {
      final manifest = jsonDecode(
        File('tool/expanded_sign_assets.json').readAsStringSync(),
      ) as Map;
      final assets = manifest['assets'] as List;
      expect(assets, hasLength(58));
      final kinds = <String>{};
      var total = 0;
      for (final row in assets.cast<Map>()) {
        final bytes = File(row['asset'] as String).readAsBytesSync();
        final svg = utf8.decode(bytes);
        expect(bytes.length, row['bytes']);
        expect(sha256.convert(bytes).toString(), row['sha256']);
        expect(svg, contains('<title>${row['korean']}</title>'));
        expect(svg, contains('<path'));
        expect(svg, isNot(contains('<text')));
        expect(svg, isNot(contains('https://')));
        expect(
          travelCatalog.signs.singleWhere((w) => w.id == row['id']).ko,
          row['korean'],
        );
        kinds.add(row['kind'] as String);
        total += bytes.length;
      }
      expect(kinds.length, greaterThanOrEqualTo(12));
      expect(total, lessThan(200000));
    },
  );

  for (var old = 0; old < 4; old++) {
    test(
      'legacy reading phase $old migrates without rewriting user records on read',
      () async {
        final raw = jsonEncode({
          'categoryId': 'cafe',
          'step': old,
          'signId': 'sign:takeaway',
          'item': 1,
          'offset': 72.5,
        });
        SharedPreferences.setMockInitialValues({
          ReadingPositionStore.key: raw,
          LearningStore.key: 'legacy-learning',
          PathStore.key: 'legacy-stages',
          TravelStore.key: 'legacy-phrases',
        });
        final prefs = await SharedPreferences.getInstance();
        final reading = ReadingPositionStore(prefs);
        addTearDown(reading.dispose);
        final position = reading.value!;
        expect(position.step, [1, 0, 2, 2][old]);
        expect(
          position.conversationSection,
          old == 3 ? 'dialogues' : 'expressions',
        );
        expect(position.item, 1);
        expect(position.offset, 72.5);
        expect(position.signId, old == 1 ? 'sign:takeaway' : null);
        expect(prefs.getString(ReadingPositionStore.key), raw);
        expect(await reading.record(position), isTrue);
        final restored = ReadingPositionStore(prefs);
        addTearDown(restored.dispose);
        expect(restored.value!.toJson(), position.toJson());
        expect(prefs.getString(LearningStore.key), 'legacy-learning');
        expect(prefs.getString(PathStore.key), 'legacy-stages');
        expect(prefs.getString(TravelStore.key), 'legacy-phrases');
      },
    );
  }

  test('explicit phase completion persists separately and corrupt/future data is preserved', () async {
    final prefs = await SharedPreferences.getInstance();
    final reading = ReadingPositionStore(prefs);
    addTearDown(reading.dispose);
    await Future.wait([
      reading.completePhase('cafe', 0),
      reading.completePhase('cafe', 2),
    ]);
    final restored = ReadingPositionStore(prefs);
    addTearDown(restored.dispose);
    expect(restored.completedPhases('cafe'), {0, 2});
    expect(prefs.get(LearningStore.key), isNull);
    expect(prefs.get(PathStore.key), isNull);
    expect(prefs.get(TravelStore.key), isNull);
    for (final raw in [
      '{',
      '{"version":3,"categories":{}}',
      '{"version":2,"categories":{"future-topic":[0]}}',
      '{"version":2,"categories":{"cafe":[9]}}',
    ]) {
      await prefs.setString(ReadingPositionStore.progressKey, raw);
      final bad = ReadingPositionStore(prefs);
      expect(await bad.completePhase('cafe', 1), isFalse);
      expect(bad.saveFailed, isTrue);
      expect(prefs.getString(ReadingPositionStore.progressKey), raw);
      bad.dispose();
    }
  });

  test('failed completion storage never invents completed phases', () async {
    SharedPreferencesStorePlatform.instance = RejectingPreferences();
    final prefs = await SharedPreferences.getInstance();
    final reading = ReadingPositionStore(prefs);
    addTearDown(reading.dispose);
    expect(await reading.completePhase('restaurant', 0), isFalse);
    expect(reading.completedPhases('restaurant'), isEmpty);
    expect(reading.saveFailed, isTrue);
    expect(prefs.getString(ReadingPositionStore.progressKey), isNull);
  });

  test('legacy saved text and source stay neutral; only new results acquire engine metadata', () async {
    final prefs = await SharedPreferences.getInstance();
    final old = {
      'id': 'saved:old',
      'ko': '원래 문장',
      'en': 'Original text',
      'savedAt': '2026-10-20T10:00:00.000Z',
    };
    await prefs.setString(
      TravelStore.key,
      jsonEncode({
        'version': 1,
        'saved': [old],
        'states': {},
      }),
    );
    final store = TravelStore(prefs);
    addTearDown(store.dispose);
    expect(store.saved.single.engine, isNull);
    expect(store.saved.single.origin, isNull);
    expect(
      await store.add(
        '원래 문장',
        'Original text',
        engine: 'hy-c',
        origin: 'device',
      ),
      PhraseSave.duplicate,
    );
    expect(store.saved.single.toJson(), old);
    expect(
      await store.add('새 문장', 'New text', engine: 'hy-c', origin: 'device'),
      PhraseSave.saved,
    );
    final restored = TravelStore(prefs);
    addTearDown(restored.dispose);
    expect(
      restored.saved.singleWhere((p) => p.id == 'saved:old').toJson(),
      old,
    );
    final newer = restored.saved.singleWhere((p) => p.ko == '새 문장');
    expect(newer.engine, 'hy-c');
    expect(newer.origin, 'device');
  });

  test('missing model blocks inference; refreshing after import enables the same HY-C engine', () async {
    final model = ExistingHyModel()..failure = 'missing';
    final runtime = RecordingHyRuntime();
    final engine = HyCTranslationEngine(
      models: model,
      runtimeFactory: () => runtime,
      terminologyLoader: () async => HyTerminology([]),
    );
    final voice = ConversationVoice();
    final controller = ConversationController(voice: voice, engine: engine)
      ..autoTts = false;
    addTearDown(() async {
      controller.dispose();
      voice.dispose();
      await engine.releaseModel();
      engine.dispose();
    });
    await controller.refreshModelAvailability();
    expect(controller.canTranslate, isFalse);
    expect(
      await controller.send('Where is the station?', fromKorean: false),
      isFalse,
    );
    expect(controller.messages, isEmpty);
    expect(runtime.prompts, isEmpty);
    model.failure = null;
    await controller.refreshModelAvailability();
    expect(controller.canTranslate, isTrue);
    expect(
      await controller.send('Where is the station?', fromKorean: false),
      isTrue,
    );
    expect(runtime.prompts.single, contains('Where is the station?'));
    expect(controller.messages.single.result!.engine, 'hy-c');
    expect(model.verifications, 1);
  });
}
