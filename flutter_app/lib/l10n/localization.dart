import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'generated/app_localizations.dart';
import 'generated/app_localizations_en.dart';
import 'message_catalog.dart';
import '../widgets/emergency_access.dart';
import '../widgets/stable_icon.dart';
import '../theme/category_theme.dart';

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
const languageCodes = {
  'en': 'EN',
  'ko-KR': 'KR',
  'zh-CN': 'CN',
  'ja-JP': 'JP',
  'zh-TW': 'TW',
  'zh-HK': 'HK',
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

// Native ARB/ICU number messages. Never join a count to a translated noun.
AppLocalizations _countMessages(BuildContext context) =>
    Localizations.of<AppLocalizations>(context, AppLocalizations) ??
    AppLocalizationsEn();
String wordCountLabel(BuildContext context, int count) =>
    _countMessages(context).rWordCount(count);
String signCountLabel(BuildContext context, int count) =>
    _countMessages(context).rSignCount(count);
String resultCountLabel(BuildContext context, int count) =>
    _countMessages(context).rResultCount(count);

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
    if (numericCountTemplates.contains(p.entry.key) &&
        List.generate(
          p.matches.length,
          (i) => match[i + 1]!,
        ).any((value) => int.tryParse(value) == null)) {
      continue;
    }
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
  final bool home;
  const LanguageMenu({super.key, this.home = false});
  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    if (controller == null) return const SizedBox.shrink();
    final selected = supportedLocale(Localizations.localeOf(context));
    final code = localeId(selected);
    final theme = Theme.of(context);
    const accent = Color(0xff176b60);
    // A small ivory popover under the button. Only the menu's look changes;
    // selection still goes through the shared LocaleScope controller.
    return Theme(
      data: theme.copyWith(
        highlightColor: const Color(0x14176b60),
        splashColor: const Color(0x14176b60),
      ),
      child: PopupMenuButton<Locale>(
        key: ValueKey(home ? 'home-language' : 'ui-language-menu'),
        position: PopupMenuPosition.under,
        offset: const Offset(0, 6),
        tooltip: ui(context, 'Language'),
        initialValue: selected,
        color: const Color(0xfffffdf8),
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: const Color(0x33000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xffe7e2d6)),
        ),
        constraints: const BoxConstraints(minWidth: 220, maxWidth: 240),
        menuPadding: const EdgeInsets.symmetric(vertical: 6),
        popUpAnimationStyle: const AnimationStyle(
          duration: Duration(milliseconds: 160),
          reverseDuration: Duration(milliseconds: 120),
        ),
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
              (locale) => PopupMenuItem(
                value: locale,
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Semantics(
                  selected: locale == selected,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          languageNames[localeId(locale)]!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: locale == selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: locale == selected ? accent : null,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 22,
                        child: locale == selected
                            ? const Ri('check', size: 18, color: accent)
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Ri('globe', size: 22),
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
              const Ri('down', size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

/// A shared, pinned header. Controls and the title have explicit layout slots.
class GanpanAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? title, leading;
  final Color? backgroundColor;
  final bool automaticallyImplyLeading, centerTitle, showSos;
  final List<Widget>? actions;
  final bool stacked;
  final PreferredSizeWidget? footer;
  GanpanAppBar({
    super.key,
    required BuildContext context,
    this.title,
    this.leading,
    PreferredSizeWidget? bottom,
    this.backgroundColor,
    this.automaticallyImplyLeading = true,
    bool? centerTitle,
    this.actions,
    this.showSos = true,
  }) : centerTitle = centerTitle ?? false,
       stacked = _stackTitle(context),
       footer = _bottom(context, title, bottom);

  static bool _stackTitle(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360 ||
      MediaQuery.textScalerOf(context).scale(1) > 1.4;
  static TextStyle _style(BuildContext context) =>
      Theme.of(context).appBarTheme.titleTextStyle ??
      Theme.of(context).textTheme.titleLarge!;
  static PreferredSizeWidget? _bottom(
    BuildContext context,
    Widget? title,
    PreferredSizeWidget? bottom,
  ) {
    if (!_stackTitle(context) || title == null) return bottom;
    final style = _style(context);
    final text = title is LText
        ? (title.raw ? title.data : ui(context, title.data))
        : title is Text
        ? title.data ?? ''
        : '';
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: MediaQuery.sizeOf(context).width.clamp(0, 680) - 32);
    final height = painter.height + 12;
    painter.dispose();
    return PreferredSize(
      preferredSize: Size.fromHeight(
        height + (bottom?.preferredSize.height ?? 0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Semantics(
              header: true,
              namesRoute: true,
              child: DefaultTextStyle(
                style: style,
                softWrap: true,
                child: title,
              ),
            ),
          ),
          if (bottom != null)
            SizedBox(height: bottom.preferredSize.height, child: bottom),
        ],
      ),
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(56 + (footer?.preferredSize.height ?? 0));
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visual = CategoryThemeScope.watch(context)?.visual;
    final back =
        leading ??
        (automaticallyImplyLeading && Navigator.canPop(context)
            ? const BackButton()
            : null);
    final emergency = EmergencyAccess.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.appBarTheme.systemOverlayStyle ?? SystemUiOverlayStyle.dark,
      child: Material(
        color:
            backgroundColor ??
            visual?.canvas.withValues(alpha: .82) ??
            theme.appBarTheme.backgroundColor ??
            theme.colorScheme.surface,
        child: SafeArea(
          bottom: false,
          child: IconTheme.merge(
            data: IconThemeData(
              color:
                  theme.appBarTheme.foregroundColor ??
                  theme.colorScheme.onSurface,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      if (back != null)
                        SizedBox(width: 56, height: 56, child: back),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 16),
                          child: stacked || title == null
                              ? const SizedBox.shrink()
                              : Align(
                                  alignment: centerTitle
                                      ? Alignment.center
                                      : Alignment.centerLeft,
                                  child: Semantics(
                                    header: true,
                                    namesRoute: true,
                                    child: DefaultTextStyle(
                                      style: _style(context),
                                      softWrap: true,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      child: title!,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                      ...?actions,
                      const SizedBox(height: 56, child: LanguageMenu()),
                      if (showSos && emergency != null) ...[
                        EmergencyHelpButton(
                          key: const ValueKey('app-sos'),
                          label: ui(context, 'Emergency help'),
                        ),
                        const SizedBox(width: 16),
                      ],
                    ],
                  ),
                ),
                if (footer != null)
                  SizedBox(height: footer!.preferredSize.height, child: footer),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
