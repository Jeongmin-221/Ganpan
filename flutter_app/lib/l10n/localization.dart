import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'generated/app_localizations.dart';
import 'generated/app_localizations_en.dart';
import 'message_catalog.dart';

const uiLocales = [
  Locale('en'),
  Locale('zh', 'CN'),
  Locale('ja'),
  Locale('ko'),
];
const languageNames = {'en': 'English', 'zh': '简体中文', 'ja': '日本語', 'ko': '한국어'};
Locale supportedLocale(Locale? device) => uiLocales.firstWhere(
  (l) => l.languageCode == device?.languageCode,
  orElse: () => uiLocales.first,
);

class LocaleController extends ChangeNotifier {
  static const key = 'ganpan.ui.locale.v1';
  final SharedPreferences prefs;
  Locale? selected;
  Future<void> _writes = Future.value();
  LocaleController(this.prefs) {
    final saved = prefs.getString(key);
    if (languageNames.containsKey(saved)) {
      selected = supportedLocale(Locale(saved!));
    }
  }
  Future<bool> select(Locale locale) {
    final next = supportedLocale(locale);
    selected = next;
    notifyListeners();
    var ok = false;
    final write = _writes.then((_) async {
      try {
        ok = await prefs.setString(key, next.languageCode);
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
String uiMessage(BuildContext context, String template, List<String> args) =>
    messages[template]!(
      Localizations.of<AppLocalizations>(context, AppLocalizations) ??
          AppLocalizationsEn(),
      args,
    );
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
    final code = Localizations.localeOf(context).languageCode;
    return PopupMenuButton<Locale>(
      key: const ValueKey('ui-language-menu'),
      tooltip: ui(context, 'Language'),
      initialValue: supportedLocale(Locale(code)),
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
              checked: locale.languageCode == code,
              child: Text(languageNames[locale.languageCode]!),
            ),
          )
          .toList(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 22),
            if (MediaQuery.sizeOf(context).width >= 400 &&
                MediaQuery.textScalerOf(context).scale(1) < 1.4) ...[
              const SizedBox(width: 4),
              Text(
                languageNames[code] ?? 'English',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ] else ...[
              const SizedBox(width: 3),
              Text(
                code.toUpperCase(),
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
