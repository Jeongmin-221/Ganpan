import 'package:flutter/material.dart';

import 'lab_controller.dart';
import 'lab_types.dart';

class OptimizationView extends StatefulWidget {
  final LabController controller;
  const OptimizationView({super.key, required this.controller});
  @override
  State<OptimizationView> createState() => _OptimizationViewState();
}

class _OptimizationViewState extends State<OptimizationView> {
  String model = 'HY', method = 'A', inputId = 'D13-TR01';
  LabController get c => widget.controller;
  @override
  Widget build(BuildContext context) {
    final suite = c.optimizationSuite;
    if (suite == null) return const Center(child: Text('8종 실험 자료 준비 전'));
    final plan = suite.plan('$model-$method', inputId);
    final loaded =
        c.selectedTranslation ==
            (model == 'TG' ? 'translategemma' : 'hy-mt2-q4') &&
        (model == 'TG' ? c.gemma.loaded : c.hy.loaded);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('번역 최적화 · 8종 비교', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          '기존 번역·11월 2일 기록과 별도 저장합니다. 모델은 하나씩 로드하며 추가 다운로드·재추론·자동 품질 점수는 없습니다.',
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: model,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '모델'),
          items: const [
            DropdownMenuItem(
              value: 'HY',
              child: Text(
                'Hy-MT2 1.8B Q4_K_M',
                overflow: TextOverflow.ellipsis,
              ),
            ),
            DropdownMenuItem(
              value: 'TG',
              child: Text(
                'TranslateGemma 4B Q4_K_M',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
          onChanged: c.busy ? null : (v) => setState(() => model = v!),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: c.busy || loaded ? null : () => c.loadOptimization(model),
          child: Text(loaded ? '해당 모델 로드됨' : '기존 GGUF 검사·로드'),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: method,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '방식'),
          items: const [
            DropdownMenuItem(value: 'A', child: Text('A · 기존 방식')),
            DropdownMenuItem(value: 'B', child: Text('B · 명시적 상황 문맥')),
            DropdownMenuItem(value: 'C', child: Text('C · 용어 지시 / 앱 검증')),
            DropdownMenuItem(value: 'D', child: Text('D · 입력 명확화 + 검증')),
          ],
          onChanged: c.busy ? null : (v) => setState(() => method = v!),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: inputId,
          isExpanded: true,
          decoration: const InputDecoration(labelText: '고정 테스트 문장'),
          items: suite.cases
              .map(
                (r) => DropdownMenuItem(
                  value: r['id'] as String,
                  child: Text(
                    '${r['id']} · ${r['split']} · ${r['source']}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          onChanged: c.busy ? null : (v) => setState(() => inputId = v!),
        ),
        const SizedBox(height: 12),
        SelectableText('원문: ${plan.input['source']}'),
        const SizedBox(height: 8),
        Text('상황: ${plan.input['context'] ?? '제공 없음 · 추측하지 않음'}'),
        Text(
          '적용 용어: ${plan.terms.map((t) => t['id']).join(', ').isEmpty ? '없음' : plan.terms.map((t) => t['id']).join(', ')}',
        ),
        Text('처리: ${plan.record['mechanism']}'),
        if (plan.rewriteRule != null)
          SelectableText('전처리 (${plan.rewriteRule}): ${plan.preparedSource}'),
        if (model == 'TG' && method == 'B')
          const Text('실험적 text 입력 방식입니다. 문맥·지시문까지 번역하면 실패로 보존합니다.'),
        ExpansionTile(
          title: const Text('실제 user-role 입력 확인'),
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(plan.modelInput),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: c.busy || !loaded
              ? null
              : () => c.runOptimization('$model-$method', inputId),
          child: Text('$model-$method 실제 번역 · 1회 호출'),
        ),
        if (c.busy && c.optimizationPreview.isNotEmpty)
          SelectableText(c.optimizationPreview),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: c.busy ? null : () => c.exportOptimization(),
              child: const Text('실험 JSONL 내보내기'),
            ),
            OutlinedButton(
              onPressed: c.busy ? null : () => c.exportOptimization(csv: true),
              child: const Text('실험 CSV 내보내기'),
            ),
            TextButton(
              onPressed: c.busy ? null : c.release,
              child: const Text('메모리 해제'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text('같은 입력의 8개 조건', style: Theme.of(context).textTheme.titleMedium),
        const Text('최신 요청별 결과입니다. 동일 버전·설정의 별도 세션 비교는 CSV/JSONL에서 확인하세요.'),
        for (final code in suite.definition['experimentIds'] as List)
          _resultCard(code as String),
      ],
    );
  }

  Widget _resultCard(String code) {
    final rows = c.optimizationResults.where(
      (r) =>
          r['kind'] == 'optimization' &&
          r['experimentId'] == code &&
          r['inputId'] == inputId,
    );
    if (rows.isEmpty) {
      return ListTile(title: Text(code), subtitle: const Text('미실행'));
    }
    final row = rows.first;
    return Card(
      child: ExpansionTile(
        title: Text('$code · ${row['status']}'),
        subtitle: Text(
          '전체 ${_ms(row['totalTranslationMs'])} · 추론 ${_ms(row['inferenceMs'])}',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('모델 원본 출력'),
                SelectableText('${row['rawModelOutput'] ?? ''}'),
                const Divider(),
                const Text('최종 출력'),
                SelectableText('${row['finalOutput'] ?? ''}'),
                if (row['error'] != null) Text('${row['error']}'),
                if (row['validation'] is Map)
                  Text(
                    '검증: ${row['validation']['status']}\n${(row['validation']['warnings'] as List).join('\n')}',
                  ),
                Text('사람 평가: ${row['assessment'] ?? '미평가'}'),
                TextButton(
                  onPressed: c.busy ? null : () => _assess(row),
                  child: const Text('의미·자연스러움·중대 오류 평가'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _ms(dynamic value) =>
      value is num ? '${value.toStringAsFixed(1)}ms' : '미측정';

  Future<void> _assess(Json row) async {
    final reviewer = TextEditingController(), notes = TextEditingController();
    final scores = <String, int>{};
    String? versus;
    bool? critical;
    final answer = await showDialog<Json>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, set) => AlertDialog(
          title: Text('${row['experimentId']} 사람 평가'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: reviewer,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: '평가자'),
                ),
                for (final entry in {
                  'meaning': '의미 정확도 50%',
                  'naturalness': '자연스러움 20%',
                  'politeness': '존댓말·상황 15%',
                  'preservation': '고유명사·수량·부정 보존 15%',
                }.entries)
                  DropdownButtonFormField<int>(
                    decoration: InputDecoration(labelText: entry.value),
                    items: [
                      for (var i = 1; i <= 5; i++)
                        DropdownMenuItem(value: i, child: Text('$i / 5')),
                    ],
                    onChanged: (v) => set(() => scores[entry.key] = v!),
                  ),
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: '같은 모델 A 대비'),
                  items: const [
                    DropdownMenuItem(value: 'improved', child: Text('개선')),
                    DropdownMenuItem(value: 'same', child: Text('동등')),
                    DropdownMenuItem(value: 'worse', child: Text('악화')),
                    DropdownMenuItem(value: 'uncertain', child: Text('판단 보류')),
                  ],
                  onChanged: (v) => set(() => versus = v),
                ),
                DropdownButtonFormField<bool>(
                  decoration: const InputDecoration(labelText: '중대 의미 오류'),
                  items: const [
                    DropdownMenuItem(value: true, child: Text('있음')),
                    DropdownMenuItem(value: false, child: Text('없음')),
                  ],
                  onChanged: (v) => set(() => critical = v),
                ),
                TextField(
                  controller: notes,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: '오류·검토 메모'),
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
                ...scores,
                'reviewer': reviewer.text,
                'versusBaseline': versus,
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
    reviewer.dispose();
    notes.dispose();
    if (answer != null) await c.assessOptimization(row, answer);
  }
}
