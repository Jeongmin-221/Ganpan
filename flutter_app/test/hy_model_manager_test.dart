// Model delivery layer: provider choice, Play AI pack states and the
// translator's offline-translation setup panel (with fake providers; real
// Google Play delivery needs Play internal testing).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/translation/hy_c_translation_engine.dart';
import 'package:ganpan/translation/hy_model_manager.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/widgets/hy_model_download_panel.dart';

import 'hy_c_integration_test.dart' show RecordingHyRuntime;

class FakeProvider implements HyModelProvider {
  @override
  final HyModelSource source;
  FakeProvider(this.source, {this.isAvailable = false, HyModelPhase? phase})
    : stateNow = HyModelState(source, phase ?? HyModelPhase.notInstalled);
  bool isAvailable;
  HyModelState stateNow;
  final controller = StreamController<HyModelState>.broadcast();
  int downloads = 0, cancels = 0, confirms = 0, verifications = 0;
  Object? downloadError;
  Object? verifyError;
  String path = '/pack/assets/models/Hy-MT2-1.8B-Q4_K_M.gguf';

  void emit(HyModelPhase phase, {int done = 0, int total = 0, String? error}) {
    stateNow = HyModelState(
      source,
      phase,
      bytesDownloaded: done,
      totalBytes: total,
      error: error,
    );
    controller.add(stateNow);
  }

  @override
  bool get supported => true;
  @override
  Future<bool> available() async => isAvailable;
  @override
  Future<HyModelState> state() async => stateNow;
  @override
  Stream<HyModelState> get updates => controller.stream;
  @override
  Future<void> download() async {
    downloads++;
    if (downloadError != null) throw downloadError!;
    stateNow = HyModelState(source, HyModelPhase.preparing);
  }

  @override
  Future<void> cancel() async {
    cancels++;
    stateNow = HyModelState(source, HyModelPhase.canceled);
  }

  @override
  Future<void> confirm() async => confirms++;
  @override
  Future<String> verifiedPath() async {
    verifications++;
    if (verifyError != null) throw verifyError!;
    return path;
  }
}

void main() {
  late FakeProvider local, play;
  late HyModelManager manager;
  setUp(() {
    local = FakeProvider(HyModelSource.local)..path = '/files/model.gguf';
    play = FakeProvider(HyModelSource.play);
    manager = HyModelManager(local: local, play: play);
  });
  tearDown(() => manager.dispose());

  group('provider choice', () {
    test(
      'an existing local model is kept and used; Play is not needed',
      () async {
        local
          ..isAvailable = true
          ..stateNow = const HyModelState(
            HyModelSource.local,
            HyModelPhase.ready,
          );
        play.isAvailable = true;
        final state = await manager.refresh();
        expect(state.source, HyModelSource.local);
        expect(state.ready, isTrue);
        expect(manager.downloadable, isFalse);
        expect(await manager.verifiedPath(), '/files/model.gguf');
        expect(play.downloads, 0);
      },
    );

    test('without a local model, a Play install offers the AI pack', () async {
      play.isAvailable = true;
      final state = await manager.refresh();
      expect(state.source, HyModelSource.play);
      expect(state.phase, HyModelPhase.notInstalled);
      expect(manager.downloadable, isTrue);
      expect(await manager.exists(), isFalse);
      // Checking never starts a download by itself.
      expect(play.downloads, 0);
    });

    test(
      'outside Play (sideloaded/dev) the local import flow remains',
      () async {
        final state = await manager.refresh();
        expect(state.source, HyModelSource.local);
        expect(state.phase, HyModelPhase.notInstalled);
        expect(manager.downloadable, isFalse);
      },
    );
  });

  group('Play download', () {
    setUp(() => play.isAvailable = true);

    test('states flow to ready and the engine gets the pack path', () async {
      await manager.refresh();
      final download = manager.download();
      // A second request (screen re-entry, double tap) does not start again.
      await manager.download();
      await download;
      expect(play.downloads, 1);
      expect(manager.current.phase, HyModelPhase.preparing);

      play.emit(HyModelPhase.downloading, done: 300, total: 1200);
      await pumpEventQueue();
      expect(manager.current.progress, .25);
      await manager.download();
      expect(play.downloads, 1);

      play.emit(HyModelPhase.waitingForWifi, done: 300, total: 1200);
      await pumpEventQueue();
      await manager.confirm();
      expect(play.confirms, 1);
      play.emit(HyModelPhase.installing, done: 1200, total: 1200);
      play.emit(HyModelPhase.ready, done: 1200, total: 1200);
      await pumpEventQueue();
      expect(manager.current.ready, isTrue);

      final runtime = RecordingHyRuntime();
      final engine = HyCTranslationEngine(
        models: manager,
        runtimeFactory: () => runtime,
      );
      await engine.translateResult(
        '계산서 주세요',
        fromKorean: true,
        progress: (_) {},
      );
      expect(runtime.paths, [play.path]);
      expect(play.verifications, 1);
      engine.dispose();
    });

    test('the engine never runs before the model is ready', () async {
      await manager.refresh();
      final runtime = RecordingHyRuntime();
      final engine = HyCTranslationEngine(
        models: manager,
        runtimeFactory: () => runtime,
      );
      await expectLater(
        engine.translateResult('안녕', fromKorean: true, progress: (_) {}),
        throwsA(
          isA<TranslationFailure>().having(
            (f) => f.code,
            'code',
            TranslationFailureCode.modelMissing,
          ),
        ),
      );
      expect(runtime.paths, isEmpty);
      expect(play.verifications, 0);
      engine.dispose();
    });

    test('a failed request reports its code and can be retried', () async {
      await manager.refresh();
      play.downloadError = PlatformException(code: 'NETWORK_ERROR');
      await manager.download();
      expect(manager.current.phase, HyModelPhase.failed);
      expect(manager.current.error, 'NETWORK_ERROR');
      play.downloadError = null;
      await manager.download();
      expect(play.downloads, 2);
      expect(manager.current.phase, HyModelPhase.preparing);
    });

    test('cancel stops an active download', () async {
      await manager.refresh();
      await manager.download();
      play.emit(HyModelPhase.downloading, done: 10, total: 100);
      await pumpEventQueue();
      await manager.cancel();
      expect(play.cancels, 1);
      expect(manager.current.phase, HyModelPhase.canceled);
    });

    test('a vanished pack file falls back to not installed', () async {
      play.stateNow = const HyModelState(
        HyModelSource.play,
        HyModelPhase.ready,
      );
      await manager.refresh();
      play.verifyError = PlatformException(code: 'modelMissing');
      await expectLater(
        manager.verifiedPath(),
        throwsA(isA<PlatformException>()),
      );
      expect(manager.current.phase, HyModelPhase.notInstalled);
    });
  });

  group('offline translation panel', () {
    Future<void> pump(WidgetTester t, VoidCallback onReady) async {
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('ko', 'KR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: HyModelDownloadPanel(manager: manager, onReady: onReady),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('explains the download and starts only on Download', (t) async {
      play.isAvailable = true;
      var ready = 0;
      await pump(t, () => ready++);
      expect(find.text('오프라인 번역 준비'), findsOneWidget);
      expect(
        find.text('인터넷 없이 번역하려면 약 1.13 GB의 AI 모델이 필요합니다.'),
        findsOneWidget,
      );
      expect(find.text('Wi-Fi 연결을 권장해요'), findsOneWidget);
      expect(play.downloads, 0);

      await t.tap(find.byKey(const ValueKey('hy-download-later')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('hy-download-panel')), findsNothing);
      expect(play.downloads, 0);
      await t.tap(find.byKey(const ValueKey('hy-download-reopen')));
      await t.pumpAndSettle();

      await t.tap(find.byKey(const ValueKey('hy-download-start')));
      await t.pump();
      expect(play.downloads, 1);
      play.emit(HyModelPhase.downloading, done: 566540224, total: 1133080448);
      await t.pump();
      expect(find.text('다운로드 중 567 MB / 1.13 GB'), findsOneWidget);
      expect(find.byKey(const ValueKey('hy-download-cancel')), findsOneWidget);

      play.emit(HyModelPhase.requiresConfirmation);
      await t.pump();
      await t.tap(find.byKey(const ValueKey('hy-download-confirm')));
      await t.pump();
      expect(play.confirms, 1);

      play.emit(HyModelPhase.ready);
      await t.pump();
      expect(find.byKey(const ValueKey('hy-download-panel')), findsNothing);
      expect(ready, 1);
      expect(t.takeException(), isNull);
    });

    testWidgets('a failure shows a reason and a retry button', (t) async {
      play
        ..isAvailable = true
        ..stateNow = const HyModelState(
          HyModelSource.play,
          HyModelPhase.failed,
          error: 'INSUFFICIENT_STORAGE',
        );
      await pump(t, () {});
      expect(find.byKey(const ValueKey('hy-download-error')), findsOneWidget);
      expect(find.textContaining('저장 공간이 부족해요'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets('development builds without Play show no download panel', (
      t,
    ) async {
      await pump(t, () {});
      expect(find.byKey(const ValueKey('hy-download-panel')), findsNothing);
    });
  });
}
