import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'generated/app_localizations.dart';
import 'generated/app_localizations_en.dart';
import 'message_catalog.dart';

const uiLocales = [
  Locale('en'),
  Locale('ko', 'KR'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans', countryCode: 'CN'),
  Locale('ja', 'JP'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'TW'),
  Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant', countryCode: 'HK'),
];
const languageNames = {
  'en': 'English',
  'ko-KR': '한국어',
  'zh-CN': '简体中文',
  'ja-JP': '日本語',
  'zh-TW': '繁體中文（台灣）',
  'zh-HK': '繁體中文（香港）',
};
String localeId(Locale locale) => locale.languageCode == 'en'
    ? 'en'
    : '${locale.languageCode}-${locale.countryCode ?? switch (locale.languageCode) {
            'ko' => 'KR',
            'ja' => 'JP',
            'zh' => locale.scriptCode == 'Hant' ? 'TW' : 'CN',
            _ => '',
          }}';
Locale supportedLocale(Locale? locale) {
  if (locale == null) return uiLocales.first;
  final exact = uiLocales
      .where((l) => localeId(l) == localeId(locale))
      .firstOrNull;
  if (exact != null) return exact;
  if (locale.languageCode == 'zh') {
    return locale.scriptCode == 'Hant' ? uiLocales[4] : uiLocales[2];
  }
  return uiLocales
          .where((l) => l.languageCode == locale.languageCode)
          .firstOrNull ??
      uiLocales.first;
}

Locale savedLocale(String? value) {
  if (value == null || value.trim().isEmpty) return uiLocales.first;
  final parts = value.trim().replaceAll('_', '-').split('-');
  if (!RegExp(r'^[A-Za-z]{2,3}$').hasMatch(parts.first)) {
    return uiLocales.first;
  }
  if (parts.length == 1) return supportedLocale(Locale(parts.first));
  return supportedLocale(
    Locale.fromSubtags(
      languageCode: parts.first,
      scriptCode: parts.where((p) => p.length == 4).firstOrNull,
      countryCode: parts
          .skip(1)
          .where((p) => p.length == 2 || p.length == 3)
          .firstOrNull,
    ),
  );
}

class LocaleController extends ChangeNotifier {
  static const key = 'ganpan.ui.locale.v1';
  final SharedPreferences prefs;
  Locale selected = uiLocales.first;
  Future<void> _writes = Future.value();
  LocaleController(this.prefs) {
    final raw = prefs.get(key);
    final saved = raw is String ? raw : null;
    selected = savedLocale(saved);
  }
  Future<bool> select(Locale locale) {
    final next = supportedLocale(locale);
    selected = next;
    notifyListeners();
    var ok = false;
    final write = _writes.then((_) async {
      try {
        ok = await prefs.setString(key, localeId(next));
      } catch (_) {
        ok = false;
      }
    });
    _writes = write;
    return write.then((_) => ok);
  }
}

class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);
  static LocaleController? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LocaleScope>()?.notifier;
}

// Only presentation strings pass through this resolver. Stored content and speech
// languages remain canonical. Generated ARB messages are the translation authority.
final _patterns = messages.entries
    .where((e) => e.key.contains(RegExp(r'\{p\d+\}')))
    .map((e) {
      final matches = RegExp(r'\{p(\d+)\}').allMatches(e.key).toList();
      var pattern = '^';
      var end = 0;
      for (final m in matches) {
        pattern += '${RegExp.escape(e.key.substring(end, m.start))}(.+?)';
        end = m.end;
      }
      pattern += RegExp.escape(e.key.substring(end)) + r'$';
      return (entry: e, regex: RegExp(pattern, dotAll: true), matches: matches);
    })
    .toList();
String ui(BuildContext context, String source) => translate(
  Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizationsEn(),
  source,
);
final missingTranslationKeys = <String>{};
void _missing(String key) {
  if (missingTranslationKeys.add(key) && kDebugMode) {
    debugPrint('Localization fallback: $key');
  }
}

String _formatEnglish(String source, List<String> args) =>
    source.replaceAllMapped(RegExp(r'\{p(\d+)\}'), (m) {
      final index = int.parse(m[1]!);
      return index < args.length ? args[index] : '';
    });

/// Stable resource keys for new UI and ID-based learning meanings. Invalid keys
/// and argument errors yield English text; technical keys never reach users.
String uiKey(
  BuildContext context,
  String key, {
  List<String> args = const [],
  String? fallback,
}) {
  final l =
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
      AppLocalizationsEn();
  return translateKey(l, key, args: args, fallback: fallback);
}

String translateKey(
  AppLocalizations l,
  String key, {
  List<String> args = const [],
  String? fallback,
}) {
  try {
    final resolver = messagesByKey[key];
    if (resolver != null) {
      final value = resolver(l, args);
      if (value.trim().isNotEmpty) return value;
    }
  } on RangeError {
    // A bad caller must not crash a learning route.
  }
  _missing(key);
  final english =
      englishMessagesByKey[key] ?? fallback ?? 'Content unavailable';
  final indexes = RegExp(r'\{p(\d+)\}').allMatches(english);
  if (indexes.any((match) => int.parse(match[1]!) >= args.length)) {
    return fallback ?? 'Content unavailable';
  }
  return _formatEnglish(english, args);
}

String uiMessage(BuildContext context, String template, List<String> args) =>
    _safeMessage(
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
          AppLocalizationsEn(),
      template,
      args,
    );
String _safeMessage(AppLocalizations l, String template, List<String> args) {
  try {
    final resolver = messages[template];
    if (resolver != null) return resolver(l, args);
  } on RangeError {
    // Keep the English source if an old string-composition caller is malformed.
  }
  _missing(template);
  return _formatEnglish(template, args);
}

String translate(AppLocalizations l, String source, [int depth = 0]) {
  if (depth > 4 || source.isEmpty) return source;
  final exact = messages[source];
  if (exact != null && !source.contains(RegExp(r'\{p\d+\}'))) {
    return exact(l, []);
  }
  for (final p in _patterns) {
    final match = p.regex.firstMatch(source);
    if (match == null) continue;
    final count =
        p.matches.map((m) => int.parse(m[1]!)).reduce((a, b) => a > b ? a : b) +
        1;
    final args = List.filled(count, '');
    for (var i = 0; i < p.matches.length; i++) {
      final value = match[i + 1]!;
      // Raw transcript/target captures are not user-interface text.
      final raw =
          p.entry.key.startsWith('Recognized:') ||
          p.entry.key.startsWith('Target:') ||
          p.entry.key.startsWith('Text alternative:');
      args[int.parse(p.matches[i][1]!)] = raw
          ? value
          : translate(l, value, depth + 1);
    }
    return p.entry.value(l, args);
  }
  for (final separator in ['\n', ' · ']) {
    if (source.contains(separator)) {
      return source
          .split(separator)
          .map((s) => translate(l, s, depth + 1))
          .join(separator);
    }
  }
  return source;
}

class LText extends StatelessWidget {
  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final String? semanticsLabel;
  final bool raw;
  const LText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.semanticsLabel,
    this.raw = false,
  });
  @override
  Widget build(BuildContext context) => Text(
    raw ? data : ui(context, data),
    style: style,
    textAlign: textAlign,
    maxLines: maxLines,
    overflow: overflow,
    softWrap: softWrap,
    semanticsLabel: semanticsLabel == null
        ? null
        : ui(context, semanticsLabel!),
  );
}

class LanguageMenu extends StatelessWidget {
  const LanguageMenu({super.key});
  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    if (controller == null) return const SizedBox.shrink();
    final selected = supportedLocale(Localizations.localeOf(context));
    final code = localeId(selected);
    return PopupMenuButton<Locale>(
      key: const ValueKey('ui-language-menu'),
      tooltip: ui(context, 'Language'),
      initialValue: selected,
      onSelected: (locale) async {
        final ok = await controller.select(locale);
        if (!ok && context.mounted) {
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(
              content: LText('Language could not be saved. Please retry.'),
            ),
          );
        }
      },
      itemBuilder: (_) => uiLocales
          .map(
            (locale) => CheckedPopupMenuItem(
              value: locale,
              checked: locale == selected,
              child: Text(languageNames[localeId(locale)]!),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 22),
            if (MediaQuery.sizeOf(context).width >= 600 &&
                MediaQuery.textScalerOf(context).scale(1) < 1.4) ...[
              const SizedBox(width: 4),
              Text(
                languageNames[code] ?? 'English',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ] else ...[
              const SizedBox(width: 3),
              Text(
                (selected.countryCode ?? selected.languageCode).toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
            const Icon(Icons.arrow_drop_down, size: 18),
          ],
        ),
      ),
    );
  }
}

class GanpanAppBar extends AppBar {
  GanpanAppBar({
    super.key,
    required BuildContext context,
    Widget? title,
    super.leading,
    super.bottom,
    super.backgroundColor,
    super.automaticallyImplyLeading,
    super.centerTitle,
    List<Widget>? actions,
  }) : super(
         title: title == null
             ? null
             : DefaultTextStyle.merge(
                 maxLines: 2,
                 softWrap: true,
                 overflow: TextOverflow.ellipsis,
                 child: title,
               ),
         toolbarHeight: MediaQuery.textScalerOf(context).scale(1) > 1.4
             ? 96
             : 56,
         actions: [...?actions, const LanguageMenu()],
       );
}
