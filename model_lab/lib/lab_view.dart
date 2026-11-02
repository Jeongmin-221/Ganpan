import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'lab_controller.dart';
import 'lab_types.dart';
import 'optimization_view.dart';

class ModelLabApp extends StatefulWidget {
  final LabController controller;
  const ModelLabApp({super.key, required this.controller});
  @override
  State<ModelLabApp> createState() => _ModelLabAppState();
}

class _ModelLabAppState extends State<ModelLabApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      widget.controller.cancel(releaseWhenIdle: true);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Traversation Model Lab',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff245b55)),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
    ),
    home: ModelLabView(controller: widget.controller),
  );
}

class ModelLabView extends StatefulWidget {
  final LabController controller;
  const ModelLabView({super.key, required this.controller});
  @override
  State<ModelLabView> createState() => _ModelLabViewState();
}

class _ModelLabViewState extends State<ModelLabView> {
  final translationText = TextEditingController(),
      speechText = TextEditingController(text: '안녕하세요. 감사합니다.');
  bool fromKorean = false;
  String translationInputId = 'custom', speechInputId = 'TT01';
  double rate = 1;
  LabController get c => widget.controller;
  @override
  void dispose() {
    translationText.dispose();
    speechText.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: c,
    builder: (context, _) => DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Model Lab · 개발 전용'),
          bottom: const TabBar(
            tabs: [
              Tab(text: '번역'),
              Tab(text: '음성'),
              Tab(text: '기록·출처'),
              Tab(text: '8종 비교'),
            ],
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      c.initialized
                          ? '${c.device['model']} · Android ${c.device['android']} · 별도 앱/저장소'
                          : '실제 모델 출력만 기록 · 성능/품질 점수 자동 추정 없음',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Text(c.status, key: const Key('lab-status')),
                    ),
                    if (c.busy) ...[
                      const SizedBox(height: 8),
                      LinearProgressIndicator(value: c.downloadProgress),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: c.cancel,
                          icon: const Icon(Icons.stop),
                          label: const Text('중단 요청'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: !c.initialized
                    ? Center(
                        child: c.busy
                            ? const CircularProgressIndicator()
                            : OutlinedButton(
                                onPressed: c.initialize,
                                child: const Text('초기화 다시 시도'),
                              ),
                      )
                    : TabBarView(
                        children: [
                          _translation(),
                          _speech(),
                          _history(),
                          OptimizationView(controller: c),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _page(List<Widget> children) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      for (final child in children)
        Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
    ],
  );
  Widget _chooser(
    String label,
    List<Candidate> values,
    String selected,
    ValueChanged<String> onChange,
  ) => DropdownButtonFormField<String>(
    key: ValueKey('$label-$selected'),
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: values
        .map(
          (value) => DropdownMenuItem(
            value: value.id,
            child: Text(value.name, overflow: TextOverflow.ellipsis),
          ),
        )
        .toList(),
    onChanged: c.busy
        ? null
        : (value) {
            if (value != null) onChange(value);
          },
  );
  Widget _candidate(Candidate value) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${value.kind} · 라이선스 ${value.licenseStatus}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          Text(
            value.enabled
                ? '코드 연결 · 기기별 실행/품질 검증 필요'
                : '실행 어댑터 미구현 · 결과를 생성하지 않습니다.',
          ),
          const SizedBox(height: 8),
          Text(value.data['reason'] as String),
          if (value.data['quantizedBytes'] != null)
            Text('선택 파일: ${_bytes(value.data['quantizedBytes'] as num)}'),
          Text('조건: ${value.data['license']}'),
          if (value.data['researchOnly'] == true)
            const Text('개발 전용 개인 연구 · 출시 승인 아님'),
          if (value.data['bundleDownloadBytes'] is num)
            Text(
              '전체 번들 다운로드 ${_bytes(value.data['bundleDownloadBytes'] as num)} · 설치 ${_bytes(value.data['bundleInstalledBytes'] as num)}',
            ),
          if (value.artifact != null) ...[
            Text('revision: ${value.artifact!.revision}'),
            SelectableText('SHA-256: ${value.artifact!.sha256}'),
            Text(
              (value.id == 'translategemma' ? c.gemmaPresent : c.modelPresent)
                  ? '파일 있음 · 로드 전 SHA-256 재검사'
                  : '파일 미설치',
            ),
          ],
          TextButton.icon(
            onPressed: () => _source(value),
            icon: const Icon(Icons.open_in_new),
            label: const Text('공식 출처·이용 조건'),
          ),
        ],
      ),
    ),
  );

  Widget _translation() => _page([
    _chooser(
      '번역 후보',
      c.candidates.where((v) => v.domain == 'translation').toList(),
      c.selectedTranslation,
      (id) => unawaited(c.selectTranslation(id)),
    ),
    _candidate(c.translator),
    if (c.translator.enabled)
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed:
                c.busy ||
                    (c.selectedTranslation == 'hy-mt2-q4' && c.modelPresent) ||
                    (c.selectedTranslation == 'translategemma' &&
                        c.gemmaPresent)
                ? null
                : _prepare,
            child: Text(
              c.selectedTranslation == 'mlkit'
                  ? (c.mlPrepared ? '언어팩 준비됨 · 확인' : 'KO/EN 언어팩 준비')
                  : '선택 모델 다운로드',
            ),
          ),
          if (c.selectedTranslation == 'hy-mt2-q4') ...[
            FilledButton(
              onPressed: c.busy || !c.modelPresent || c.hyLoaded
                  ? null
                  : c.loadHy,
              child: Text(c.hyLoaded ? '메모리 로드됨' : '검사 후 모델 로드'),
            ),
            TextButton(
              onPressed: c.busy || !c.modelPresent ? null : _delete,
              child: const Text('다운로드 모델 삭제'),
            ),
          ],
          if (c.selectedTranslation == 'mozilla') ...[
            FilledButton(
              onPressed: c.busy || !c.mozillaPresent
                  ? null
                  : () => c.loadMozilla(fromKorean),
              child: Text(
                c.mozilla?.direction == fromKorean
                    ? '현재 방향 로드됨 · 다시 로드'
                    : '현재 방향 검사 후 로드',
              ),
            ),
            TextButton(
              onPressed: c.busy || !c.mozillaPresent
                  ? null
                  : () async {
                      if (await _confirm(
                        'Mozilla 번들 삭제',
                        '이 Lab의 Mozilla 모델·WASM 관리 파일만 삭제합니다.',
                        '번들 삭제',
                      )) {
                        await c.deleteMozilla();
                      }
                    },
              child: const Text('Mozilla 다운로드 삭제'),
            ),
          ],
          if (c.selectedTranslation == 'translategemma') ...[
            FilledButton(
              onPressed: c.busy || !c.gemmaPresent || c.gemma.loaded
                  ? null
                  : c.loadGemma,
              child: Text(c.gemma.loaded ? '메모리 로드됨' : '검사 후 모델 로드'),
            ),
            TextButton(
              onPressed: c.busy || !c.gemmaPresent
                  ? null
                  : () async {
                      if (await _confirm(
                        'TranslateGemma 삭제',
                        '이 Lab의 TranslateGemma 관리 파일만 삭제합니다.',
                        '모델 삭제',
                      )) {
                        await c.deleteGemma();
                      }
                    },
              child: const Text('TranslateGemma 다운로드 삭제'),
            ),
          ],
          OutlinedButton(
            onPressed: c.busy ? null : c.release,
            child: const Text('메모리 해제'),
          ),
        ],
      ),
    DropdownButtonFormField<String>(
      isExpanded: true,
      decoration: const InputDecoration(labelText: '공통 문장 · D13 회귀 입력'),
      items: c.translationCorpus
          .map(
            (row) => DropdownMenuItem(
              value: row['id'] as String,
              child: Text(
                '${row['id']} · ${row['source']}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: c.busy
          ? null
          : (id) {
              final row = c.translationCorpus.firstWhere(
                (row) => row['id'] == id,
              );
              setState(() {
                translationInputId = id!;
                translationText.text = row['source'] as String;
                fromKorean = row['fromKorean'] as bool;
              });
            },
    ),
    SegmentedButton<bool>(
      segments: const [
        ButtonSegment(value: false, label: Text('영어 → 한국어')),
        ButtonSegment(value: true, label: Text('한국어 → 영어')),
      ],
      selected: {fromKorean},
      onSelectionChanged: c.busy
          ? null
          : (values) => setState(() {
              fromKorean = values.first;
              translationInputId = 'custom';
            }),
    ),
    TextField(
      controller: translationText,
      enabled: !c.busy,
      maxLines: 4,
      maxLength: 1000,
      decoration: const InputDecoration(
        labelText: '원문',
        helperText: '같은 문장을 모델별로 실행하세요. 자동 서버 전송은 없습니다.',
      ),
      onChanged: (_) => translationInputId = 'custom',
    ),
    FilledButton.icon(
      onPressed: c.busy || !c.translator.enabled
          ? null
          : () => c.translate(
              translationText.text,
              fromKorean,
              translationInputId,
            ),
      icon: const Icon(Icons.translate),
      label: const Text('실제 번역 실행'),
    ),
    if (c.preview.isNotEmpty)
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('실제 응답 · 진행 중에는 미완성일 수 있습니다.'),
              const SizedBox(height: 8),
              SelectableText(c.preview),
              if (c.selectedTranslation == 'mlkit') _googleCredit(),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () =>
                      Clipboard.setData(ClipboardData(text: c.preview)),
                  icon: const Icon(Icons.copy),
                  label: const Text('응답 복사'),
                ),
              ),
            ],
          ),
        ),
      ),
    const Text(
      'GGUF: CPU 4 threads · context 2048 · 출력 최대 256 tokens · seed 42. '
      'Hy-MT2는 공식 샘플링, TranslateGemma는 전용 언어 코드 템플릿과 greedy 설정을 사용합니다. '
      '모델별 로딩·추론 시간은 기록 탭에서 확인하세요. 실제 기기 측정 전 점수는 비워 둡니다.',
    ),
  ]);

  Widget _speech() => _page([
    _chooser(
      'TTS 후보',
      c.candidates
          .where(
            (v) =>
                v.domain == 'tts' && v.id != 'android-tts' && v.id != 'sherpa',
          )
          .toList(),
      c.selectedSpeech,
      (id) => unawaited(c.selectSpeech(id)),
    ),
    _candidate(c.speechCandidate),
    const Text(
      'Google/Samsung은 설치된 기기 서비스이며 실제 연결 package가 다르면 차단합니다. '
      'Supertonic은 개인 연구용 내장 CPU 모델입니다. 모든 출력은 AI 합성음입니다.',
    ),
    if (c.selectedSpeech == 'supertonic3')
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: c.busy
                ? null
                : () async {
                    if (await _confirm(
                      'Supertonic 개인 연구용 다운로드',
                      'OpenRAIL-M 원문·사용 제한을 확인하고 준수하세요. 원본 모델과 코드 라이선스는 다릅니다. '
                          '직접 파일 다운로드 약 145.30 MB, 동일 설치 크기이며 native runtime은 APK에 별도 포함됩니다. '
                          '이 APK는 연구 전용으로 출시·음질 승인 상태가 아닙니다. AI 합성음임을 표시해야 합니다.',
                      '조건 확인 · 연구용 다운로드',
                    )) {
                      await c.prepareSpeech();
                    }
                  },
            child: const Text('Supertonic 선택 다운로드'),
          ),
          TextButton(
            onPressed: c.busy || !c.supertonicPresent
                ? null
                : () async {
                    if (await _confirm(
                      'Supertonic 삭제',
                      '이 Lab의 Supertonic 관리 모델만 삭제합니다.',
                      '모델 삭제',
                    )) {
                      await c.deleteSupertonic();
                    }
                  },
            child: const Text('Supertonic 모델 삭제'),
          ),
        ],
      ),
    OutlinedButton.icon(
      onPressed:
          c.busy ||
              !c.speechCandidate.enabled ||
              (c.selectedSpeech == 'supertonic3' && !c.supertonicPresent)
          ? null
          : c.loadVoices,
      icon: const Icon(Icons.record_voice_over),
      label: Text(
        c.selectedSpeech == 'supertonic3'
            ? 'Supertonic 검사·로드·화자 조회'
            : '설치된 한국어 오프라인 음성 조회',
      ),
    ),
    if (c.voices.isNotEmpty)
      DropdownButtonFormField<String>(
        key: ValueKey('voice-${c.selectedSpeech}-${c.voice}'),
        initialValue: c.voice,
        isExpanded: true,
        decoration: const InputDecoration(labelText: '오프라인 화자'),
        items: c.voices
            .map(
              (v) => DropdownMenuItem(
                value: v['name'] as String,
                child: Text(
                  '${v['name']} · ${v['locale']}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: c.busy
            ? null
            : (value) {
                c.voice = value;
                c.refresh();
              },
      ),
    DropdownButtonFormField<String>(
      initialValue: 'TT01',
      isExpanded: true,
      decoration: const InputDecoration(labelText: '한국어 공통 테스트 문장'),
      items: c.speechCorpus
          .map(
            (row) => DropdownMenuItem(
              value: row['id'] as String,
              child: Text(
                '${row['id']} · ${row['source']}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(),
      onChanged: c.busy
          ? null
          : (id) {
              final row = c.speechCorpus.firstWhere((row) => row['id'] == id);
              setState(() {
                speechInputId = id!;
                speechText.text = row['source'] as String;
              });
            },
    ),
    TextField(
      controller: speechText,
      enabled: !c.busy,
      maxLines: 3,
      maxLength: 1000,
      decoration: const InputDecoration(labelText: '한국어 낭독 원문'),
      onChanged: (_) => speechInputId = 'custom',
    ),
    Text('속도 ${rate.toStringAsFixed(2)} · Android native rate 1.0이 기본'),
    Slider(
      value: rate,
      min: .5,
      max: 1.25,
      divisions: 15,
      label: rate.toStringAsFixed(2),
      onChanged: c.busy ? null : (value) => setState(() => rate = value),
    ),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: c.busy || c.voice == null
              ? null
              : () => c.speak(speechText.text, speechInputId, rate),
          icon: const Icon(Icons.play_arrow),
          label: const Text('재생 · 다시 눌러 반복'),
        ),
        OutlinedButton(
          onPressed: c.busy || c.voice == null
              ? null
              : () => c.speak(
                  speechText.text,
                  speechInputId,
                  rate,
                  saveWav: true,
                ),
          child: const Text('WAV 생성·저장'),
        ),
        OutlinedButton(
          onPressed: c.busy || c.latestAudio == null ? null : c.exportAudio,
          child: const Text('마지막 WAV 내보내기'),
        ),
      ],
    ),
    const Text(
      '첫 PCM 콜백 지연은 실제 스피커에서 들리는 첫 소리와 다릅니다. '
      '재생 시간과 합성 시간을 구분해 기록하며, WAV 생성 시 오디오 길이와 RTF를 계산합니다.',
    ),
    if (c.engines.isNotEmpty)
      ExpansionTile(
        title: const Text('설치된 TTS 서비스 정보'),
        children: [
          for (final engine in c.engines)
            ListTile(
              title: Text('${engine['label']}'),
              subtitle: Text('${engine['package']} · ${engine['version']}'),
            ),
        ],
      ),
  ]);

  Widget _history() {
    final rows = c.history;
    final translations = rows
        .where(
          (r) =>
              r['engine'] == c.selectedTranslation &&
              r['kind'] == 'translation' &&
              r['status'] == 'ok',
        )
        .toList();
    final cohort = translations.isEmpty ? null : translations.first;
    final summary = latencySummary(
      translations.where(
        (r) =>
            cohort != null &&
            r['input'] == cohort['input'] &&
            r['fromKorean'] == cohort['fromKorean'] &&
            r['runtime'] == cohort['runtime'] &&
            r['modelRevision'] == cohort['modelRevision'] &&
            r['buildMode'] == cohort['buildMode'] &&
            r['warmScope'] == cohort['warmScope'] &&
            jsonEncode(r['device']) == jsonEncode(cohort['device']) &&
            jsonEncode(r['parameters']) == jsonEncode(cohort['parameters']),
      ),
    );
    return _page([
      Text(
        '실제 실행 기록 ${rows.length}개',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Text(
        '${c.translator.name} · 최신 문장·방향·설정이 같은 반복 성공 ${summary['count']}회\n'
        '평균 ${_ms(summary['meanMs'])} · p95 ${_ms(summary['p95Ms'])}',
      ),
      const Text(
        '표본이 적으면 순위를 정하지 마세요. RAM은 250ms 표본의 앱 PSS로, 순간 최대값과 시스템 TTS 프로세스를 포함하지 않습니다. '
        '오프라인 확인·SoC 발열·배터리 에너지·가중 점수는 자동 추정하지 않습니다.',
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton(
            onPressed: c.busy || rows.isEmpty ? null : c.exportResults,
            child: const Text('전체 JSONL 내보내기'),
          ),
          OutlinedButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Traversation Model Lab',
            ),
            child: const Text('라이선스 고지'),
          ),
        ],
      ),
      if (rows.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Text('아직 실제 결과가 없습니다. 문장 선택 후 번역·음성을 실행하면 기록됩니다.'),
        ),
      for (final row in rows.take(40))
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${row['engine']} · ${row['inputId']} · ${row['status']}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SelectableText('${row['input']}'),
                if (row['output'] != null) ...[
                  const Divider(),
                  SelectableText(row['output'] as String),
                ],
                if (row['engine'] == 'mlkit' && row['output'] != null)
                  _googleCredit(),
                if (row['error'] != null)
                  Text(
                    '${row['error']}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                Text(
                  '번역 호출 ${_ms(row['inferenceMs'])} · 모델 로드 ${_ms(row['loadMs'])}\n'
                  '첫 PCM ${_ms(row['firstAudioCallbackMs'])} · onStart ${_ms(row['onStartMs'])}\n'
                  '합성/재생 작업 ${_ms(row['nativeOperationMs'])} · RTF ${row['rtf'] ?? '미측정'}\n'
                  '표본 최대 앱 PSS ${row['peakObservedAppPssKiB'] == null ? '미측정' : '${(row['peakObservedAppPssKiB'] as num) / 1024} MiB'}',
                ),
                if (row['assessment'] != null)
                  Text('사람 평가: ${jsonEncode(row['assessment'])}'),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Clipboard.setData(
                        ClipboardData(text: jsonEncode(row)),
                      ),
                      child: const Text('기록 복사'),
                    ),
                    TextButton(
                      onPressed:
                          c.busy ||
                              row['status'] != 'ok' ||
                              row['kind'] == 'model-load'
                          ? null
                          : () => _assess(row),
                      child: const Text('사람 평가 입력'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      if (rows.length > 40)
        const Text('화면에는 최신 40개만 표시합니다. 전체 기록은 JSONL로 내보내세요.'),
      ExpansionTile(
        title: const Text('전체 후보·라이선스 분류'),
        children: [
          for (final value in c.candidates)
            ListTile(
              title: Text('${value.name} · ${value.licenseStatus}'),
              subtitle: Text('${value.kind} · ${value.implementation}'),
              onTap: () => _source(value),
            ),
        ],
      ),
    ]);
  }

  Widget _googleCredit() => InkWell(
    onTap: () => launchUrl(
      Uri.parse('https://translate.google.com/'),
      mode: LaunchMode.externalApplication,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(
            'assets/google-translate.png',
            height: 24,
            semanticLabel: 'Google Translate',
          ),
          const Text('Google Translate 자동 번역 · 오류가 있을 수 있습니다.'),
        ],
      ),
    ),
  );
  String _ms(dynamic value) =>
      value is num ? '${value.toStringAsFixed(1)} ms' : '미측정';
  String _bytes(num bytes) => '${(bytes / 1000000).toStringAsFixed(2)} MB';
  Future<void> _source(Candidate value) async {
    if (!await launchUrl(
      Uri.parse(value.data['source'] as String),
      mode: LaunchMode.externalApplication,
    )) {
      c.updateStatus('출처 링크를 여는 앱이 없습니다. ${value.data['source']}');
    }
  }

  Future<bool> _confirm(String title, String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(message)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;
  Future<void> _prepare() async {
    final isMl = c.selectedTranslation == 'mlkit';
    if (await _confirm(
      '선택 모델 준비',
      isMl
          ? 'KO/EN 언어팩을 Google SDK로 준비합니다. Wi-Fi 연결이 필요할 수 있습니다. 사용자 문장은 전송하지 않습니다.'
          : c.selectedTranslation == 'mozilla'
          ? '개발 전용 개인 연구용 Mozilla 번들입니다. 공식 모델·WASM 약 80.33 MB를 다운로드하며 해제 후 약 110.97 MB입니다. '
                'MPL-2.0 원문과 소스 경로를 확인하세요. 출시 전 전체 소스 제공·고지 의무 검토가 필요합니다. '
                '원본과 해제 파일 SHA-256을 검사합니다. 모델 로드는 별도이며 WebView renderer RAM도 별도로 측정해야 합니다.'
          : c.selectedTranslation == 'translategemma'
          ? '개인 연구용 제3자 TranslateGemma Q4 파일 2.490 GB입니다. 원본 Google Gemma 이용 조건 동의를 먼저 완료해야 합니다. '
                '앱 라이선스 화면의 Gemma 약관·금지 용도 정책과 양자화 출처를 확인하세요. '
                '고정 revision·크기·SHA-256을 검증하고, 모델 로딩은 별도입니다. 출시용 승인은 별도 검토가 필요합니다. '
                '중단 시 부분 파일은 삭제하며 이어받기는 지원하지 않습니다.'
          : '공식 Hy-MT2 Q4 파일 1.133 GB를 이 앱의 전용 저장소로 다운로드합니다. '
                '파일 크기와 SHA-256을 검증하며 최소 파일 크기 + 256 MiB 여유 공간이 필요합니다. '
                'Apache 2.0 및 앱의 라이선스 고지를 확인한 뒤 진행하세요. 모델을 자동 실행하지 않습니다. '
                '중단 시 부분 파일은 삭제하며 이어받기는 구현하지 않았습니다.',
      '조건 확인 · 다운로드',
    )) {
      await c.prepare();
    }
  }

  Future<void> _delete() async {
    if (await _confirm(
      'Model Lab 모델 삭제',
      '이 실험 앱에 다운로드한 Hy-MT2 파일을 삭제합니다. '
          'Traversation의 학습 기록과 서버 파일에는 접근하지 않습니다.',
      '모델 삭제',
    )) {
      await c.deleteHy();
    }
  }

  Future<void> _assess(Json row) async {
    int? quality, naturalness;
    bool? critical;
    final notes = TextEditingController();
    final value = await showDialog<Json>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: const Text('사람 평가 · 자동 순위 없음'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    labelText: row['kind'] == 'tts' ? '발음 정확도' : '의미 정확도',
                  ),
                  items: [
                    for (var n = 1; n <= 5; n++)
                      DropdownMenuItem(value: n, child: Text('$n / 5')),
                  ],
                  onChanged: (v) => set(() => quality = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<int>(
                  decoration: const InputDecoration(labelText: '자연스러움'),
                  items: [
                    for (var n = 1; n <= 5; n++)
                      DropdownMenuItem(value: n, child: Text('$n / 5')),
                  ],
                  onChanged: (v) => set(() => naturalness = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<bool>(
                  decoration: const InputDecoration(labelText: '중대 의미/발음 오류'),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('있음')),
                    DropdownMenuItem(value: false, child: Text('없음')),
                  ],
                  onChanged: (v) => set(() => critical = v),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notes,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: '검수자·오류·비교 메모'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, <String, dynamic>{
                'quality': quality,
                'naturalness': naturalness,
                'criticalError': critical,
                'notes': notes.text,
                'atUtc': DateTime.now().toUtc().toIso8601String(),
              }),
              child: const Text('평가 저장'),
            ),
          ],
        ),
      ),
    );
    notes.dispose();
    if (value != null) await c.assess(row, value);
  }
}
