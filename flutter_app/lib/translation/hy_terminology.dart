import 'dart:convert';

import 'package:flutter/services.dart';

/// Same reviewed glossary and HY-C prompt as Model Lab. A user-confirmed sense
/// replaces the lab fixture's explicit sense label; location is never inferred.
class HyTerminology {
  final List<Map<String, dynamic>> terms;
  HyTerminology(this.terms);
  static Future<HyTerminology> load() async {
    final value = jsonDecode(
      await rootBundle.loadString('assets/translation/hy-c-glossary.json'),
    ) as Map<String, dynamic>;
    return HyTerminology(
      (value['terms'] as List)
          .map((t) => Map<String, dynamic>.from(t as Map))
          .toList(),
    );
  }

  static const senseLabels = {
    'food-takeaway': 'Food to take away · 포장',
    'reservation-holder': 'Reservation holder · 예약 명의',
    'restaurant-bill': 'Restaurant bill · 식당 계산서',
    'rail-platform': 'Rail platform · 승강장',
    'hotel-checkout': 'Hotel check-out · 퇴실',
    'last-train': 'Last train · 막차',
    'rail-transfer': 'Rail transfer · 환승',
    'food-allergen': 'Shellfish food allergen · 조개류·갑각류',
  };

  String prompt(
    String source, {
    required bool fromKorean,
    Set<String> confirmedSenses = const {},
  }) {
    final target = fromKorean ? 'English' : 'Korean';
    final matched = terms.where((t) {
      if (!(t['senses'] as List).any(confirmedSenses.contains)) return false;
      return (t[fromKorean ? 'koAliases' : 'enAliases'] as List).any((alias) {
        final a = alias as String;
        return fromKorean
            ? source.contains(a)
            : RegExp(
                '\\b${RegExp.escape(a)}\\b',
                caseSensitive: false,
              ).hasMatch(source);
      });
    }).toList();
    if (matched.isEmpty) {
      return 'Translate the following text into $target. Note that you should only output the translated result without any additional explanation:\n\n$source';
    }
    final pairs = matched
        .map(
          (t) => fromKorean
              ? '${t['koAliases'][0]} translates to ${t['en']}'
              : '${t['en']} translates to ${t['promptKo'] ?? t['ko']}',
        )
        .join('\n');
    return 'Reference the following translations:\n$pairs\nTranslate the following text into $target. Note that you must ONLY output the translated result without any additional explanation:\n$source';
  }
}
