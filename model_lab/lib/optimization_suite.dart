import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/services.dart';

import 'lab_types.dart';

/// Reviewed, explicit-context experiments. No inference, downloads or reference lookup.
class OptimizationSuite {
  final Json definition, glossary, datasetLock;
  final List<Json> cases;
  final String assetsSha256;
  static const rulesVersion = 'reviewed-rules-v1';
  OptimizationSuite(
    this.definition,
    this.glossary,
    this.datasetLock,
    this.cases,
    this.assetsSha256,
  );
  String get id => definition['suiteId'] as String;
  static Future<OptimizationSuite> load() async {
    final raw = <String, String>{};
    for (final name in [
      'definition',
      'glossary',
      'development',
      'holdout',
      'dataset-lock',
    ]) {
      raw[name] = await rootBundle.loadString('assets/optimization/$name.json');
    }
    final lock = Json.from(jsonDecode(raw['dataset-lock']!) as Map);
    for (final name in ['definition', 'glossary', 'development', 'holdout']) {
      if (crypto.sha256.convert(utf8.encode(raw[name]!)).toString() !=
          lock['files']['$name.json']) {
        throw StateError('Frozen optimization asset changed: $name');
      }
    }
    final rows = <Json>[];
    for (final name in ['development', 'holdout']) {
      rows.addAll(
        (jsonDecode(raw[name]!)['cases'] as List).map(
          (r) => Json.from(r as Map),
        ),
      );
    }
    return OptimizationSuite(
      Json.from(jsonDecode(raw['definition']!) as Map),
      Json.from(jsonDecode(raw['glossary']!) as Map),
      lock,
      rows,
      crypto.sha256.convert(utf8.encode(jsonEncode(raw))).toString(),
    );
  }

  OptimizationPlan plan(String experimentId, String inputId) {
    if (!(definition['experimentIds'] as List).contains(experimentId)) {
      throw ArgumentError('Unknown experiment');
    }
    final row = cases.firstWhere((r) => r['id'] == inputId);
    final model = experimentId.split('-').first;
    final method = experimentId.split('-').last;
    final source = row['source'] as String;
    final ko = row['fromKorean'] as bool;
    final context = row['context'] as String?;
    final terms = method == 'C' || method == 'D'
        ? (glossary['terms'] as List).map((v) => Json.from(v as Map)).where((
            t,
          ) {
            if (!(row['allowedTerms'] as List).contains(t['id']) ||
                !(t['senses'] as List).any(
                  (s) => (row['verifiedSenses'] as List).contains(s),
                )) {
              return false;
            }
            return (t[ko ? 'koAliases' : 'enAliases'] as List).any(
              (a) => ko
                  ? source.contains(a as String)
                  : RegExp(
                      '\\b${RegExp.escape(a as String)}\\b',
                      caseSensitive: false,
                    ).hasMatch(source),
            );
          }).toList()
        : <Json>[];
    var prepared = source;
    String? rule;
    if (method == 'D') {
      final rewritten = clarify(row);
      prepared = rewritten.$1;
      rule = rewritten.$2;
    }
    final target = ko ? 'English' : 'Korean';
    var prompt = model == 'HY' ? hyMt2Prompt(prepared, ko) : prepared;
    if (method == 'B' && context != null) {
      prompt = model == 'HY'
          ? '[Background Information]\n$context\nPlease translate the following text into $target, taking the provided background information into consideration.\n[Source Text]\n$source'
          : '[LAB_CONTEXT_NOT_FOR_TRANSLATION]\n$context\n[LAB_SOURCE_TEXT]\n$source\n[LAB_SOURCE_END]\nTranslate only LAB_SOURCE_TEXT. Do not translate the context or the labels.';
    } else if (method == 'C' && model == 'HY' && terms.isNotEmpty) {
      final pairs = terms
          .map(
            (t) => ko
                ? '${t['koAliases'][0]} translates to ${t['en']}'
                : '${t['en']} translates to ${t['promptKo'] ?? t['ko']}',
          )
          .join('\n');
      prompt =
          'Reference the following translations:\n$pairs\nTranslate the following text into $target. Note that you must ONLY output the translated result without any additional explanation:\n$source';
    }
    return OptimizationPlan(
      experimentId,
      row,
      prepared,
      prompt,
      terms,
      rule,
      method == 'B' && context != null,
      assetsSha256,
    );
  }

  /// Source clarification is gated by an explicit scenario AND reviewed sense.
  /// Negation, numeric information and medical language always take the identity path.
  static (String, String?) clarify(Json row) {
    final s = row['source'] as String;
    if (row['fromKorean'] == true ||
        row['context'] == null ||
        RegExp(r'\d').hasMatch(s) ||
        _negation.hasMatch(s) ||
        _medical.hasMatch(s)) {
      return (s, null);
    }
    final senses = row['verifiedSenses'] as List;
    if (row['scenario'] == 'hotel' && senses.contains('reservation-holder')) {
      final match = RegExp(
        r'^I have a reservation under ([A-Za-z][A-Za-z .\x27-]*?)\.$',
      ).firstMatch(s);
      if (match != null) {
        return (
          'I have a reservation in the name of ${match[1]}.',
          'reservation-holder-v1',
        );
      }
    }
    if (row['scenario'] == 'restaurant' && senses.contains('food-takeaway')) {
      final pattern = RegExp(
        r'\b(this|that|it|order|food) to go\b',
        caseSensitive: false,
      );
      if (pattern.hasMatch(s)) {
        return (
          s.replaceFirstMapped(pattern, (m) => '${m[1]} for takeaway'),
          'takeaway-sense-v1',
        );
      }
    }
    if (row['scenario'] == 'restaurant' &&
        senses.contains('restaurant-bill') &&
        !s.toLowerCase().contains('restaurant bill')) {
      final pattern = RegExp(r'\bbill\b', caseSensitive: false);
      if (pattern.hasMatch(s)) {
        return (
          s.replaceFirst(pattern, 'restaurant bill'),
          'restaurant-bill-sense-v1',
        );
      }
    }
    if (row['scenario'] == 'subway' &&
        senses.contains('rail-platform') &&
        !s.toLowerCase().contains('subway platform')) {
      final pattern = RegExp(r'\bplatform\b', caseSensitive: false);
      if (pattern.hasMatch(s)) {
        return (
          s.replaceFirst(pattern, 'subway platform'),
          'rail-platform-sense-v1',
        );
      }
    }
    return (s, null);
  }

  static final _negation = RegExp(
    r"\b(not|no|never|without|isn't|don't|didn't|haven't)\b|않|아니|없|말아|말고|말아|못",
    caseSensitive: false,
  );
  static final _medical = RegExp(
    r'allerg|shellfish|penicillin|medicine|tablet|cream|breath|latex|알레르|갑각|땅콩|라텍스|크림|호흡|복약',
    caseSensitive: false,
  );

  static String csv(Iterable<Json> rows) {
    const keys = [
      'id',
      'suiteId',
      'experimentId',
      'split',
      'inputId',
      'engine',
      'modelSha256',
      'input',
      'context',
      'usedTerms',
      'preparedSource',
      'modelInput',
      'rawModelOutput',
      'finalOutput',
      'inferenceMs',
      'preprocessingMs',
      'postprocessingMs',
      'totalTranslationMs',
      'peakObservedAppPssKiB',
      'status',
      'error',
      'validation',
      'parameters',
      'assessment',
    ];
    String cell(dynamic v) {
      final text = v == null
          ? ''
          : v is String || v is num
          ? '$v'
          : jsonEncode(v);
      return '"${text.replaceAll('"', '""')}"';
    }

    return '${keys.join(',')}\r\n${rows.where((r) => r['kind'] == 'optimization').map((r) => keys.map((k) => cell(r[k])).join(',')).join('\r\n')}\r\n';
  }
}

class OptimizationPlan {
  final String experimentId, preparedSource, modelInput, assetsSha256;
  final Json input;
  final List<Json> terms;
  final String? rewriteRule;
  final bool contextApplied;
  OptimizationPlan(
    this.experimentId,
    this.input,
    this.preparedSource,
    this.modelInput,
    this.terms,
    this.rewriteRule,
    this.contextApplied,
    this.assetsSha256,
  );
  String get model => experimentId.split('-').first;
  String get method => experimentId.split('-').last;
  bool get fromKorean => input['fromKorean'] as bool;
  Json get record => {
    'experimentId': experimentId,
    'split': input['split'],
    'fromKorean': fromKorean,
    'context': input['context'],
    'scenario': input['scenario'],
    'contextProvenance': input['contextProvenance'],
    'contextApplied': contextApplied,
    'usedTerms': terms,
    'preparedSource': preparedSource,
    'modelInput': modelInput,
    'modelInputScope': 'Exact user-role content before pinned embedded template; language codes supplied separately',
    'sourceLangCode': fromKorean ? 'ko' : 'en',
    'targetLangCode': fromKorean ? 'en' : 'ko',
    'rewriteRule': rewriteRule,
    'rulesVersion': OptimizationSuite.rulesVersion,
    'assetsSha256': assetsSha256,
    'mechanism': method == 'B' && !contextApplied
        ? 'Baseline-equivalent control: no supplied context'
        : method == 'C' && model == 'HY' && terms.isEmpty
        ? 'Baseline-equivalent control: no verified matching terminology'
        : method == 'C' && model == 'TG'
        ? 'App glossary validation only; raw translation unchanged'
        : method == 'D'
        ? 'Reviewed context-gated source clarification and validation; no extra inference'
        : method == 'B' && model == 'TG'
        ? 'Experimental text wrapper, not an officially supported context API'
        : method == 'B'
        ? 'Official HY context prompt'
        : method == 'C'
        ? 'Official HY terminology prompt'
        : 'Unmodified baseline',
    'inferenceCalls': 1,
  };

  Json validate(String output) {
    final warnings = <String>[];
    final s = input['source'] as String;
    var leak = false;
    if (method == 'B' && contextApplied) {
      // Structural evidence is a task failure; no attempt to extract a convenient answer.
      leak =
          RegExp(
            r'LAB_|\[Background|\[Source|\[Context|\[번역|\[문맥|\[배경',
            caseSensitive: false,
          ).hasMatch(output) ||
          RegExp(
            r'The speaker is |화자는 |말하는 사람은 |발화자는 ',
            caseSensitive: false,
          ).hasMatch(output);
      if (leak) {
        warnings.add(
          'Context/instruction leakage: raw output preserved; experimental translation task failed',
        );
      }
    }
    if (method == 'C' || method == 'D') {
      for (final t in terms) {
        final alternatives = t[fromKorean ? 'targetEn' : 'targetKo'] as List;
        if (!alternatives.any(
          (a) => output.toLowerCase().contains((a as String).toLowerCase()),
        )) {
          warnings.add(
            'Glossary candidate missing: ${t['id']}; lexical screen only, human review required',
          );
        }
        if (t['id'] == 'shellfish') {
          warnings.add(
            'Human review: shellfish allergen scope must not be narrowed',
          );
        }
      }
    }
    if (method == 'D') {
      List<String> nums(String text) =>
          RegExp(r'\d+(?:[,.:]\d+)*')
              .allMatches(text)
              .map((m) => m[0]!.replaceAll(',', ''))
              .toList()
            ..sort();
      final before = nums(s), after = nums(output);
      if (jsonEncode(before) != jsonEncode(after)) {
        warnings.add(
          'Numeric surface forms differ: ${jsonEncode(before)} -> ${jsonEncode(after)}; dates/number words may be valid, no automatic repair',
        );
      }
      if (OptimizationSuite._negation.hasMatch(s)) {
        warnings.add(
          'Human review: negation scope and polarity are not proven by lexical checks',
        );
      }
      if (OptimizationSuite._medical.hasMatch(s)) {
        warnings.add(
          'Human review: medical/allergy detail preservation; source rewriting disabled',
        );
      }
      const names = {
        'Kim': ['Kim', '김', '킴'],
        'Hongdae': ['Hongdae', '홍대'],
        'Seoul Station': ['Seoul Station', '서울역'],
        'Namsan Library': ['Namsan Library', '남산도서관'],
        '부산': ['Busan', '부산'],
        '박민지': ['Park Minji', 'Minji Park', '박민지'],
        'C12': ['C12'],
        'D8': ['D8'],
      };
      for (final entry in names.entries) {
        if (s.contains(entry.key) &&
            !entry.value.any(
              (a) => output.toLowerCase().contains(a.toLowerCase()),
            )) {
          warnings.add('Named information needs review: ${entry.key}');
        }
      }
    }
    return {
      'status': leak
          ? 'failed'
          : warnings.isEmpty
          ? 'no-rule-warning'
          : 'needs-human-review',
      'contextLeakDetected': leak,
      'warnings': warnings,
      'qualityScore': null,
      'automaticCorrection': false,
      'scope': 'Conservative screens, not a semantic correctness or critical-error score',
    };
  }
}
