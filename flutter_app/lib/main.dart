import 'l10n/localization.dart';
import 'l10n/generated/app_localizations.dart';

import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'learning_store.dart';
import 'voice_navigation.dart';
import 'voice_service.dart';
import 'data/card_photo.dart';
import 'translation/hy_licenses.dart';
import 'reading/reading_position.dart';
import 'widgets/emergency_access.dart';
import 'widgets/route_entry_boundary.dart';
import 'reference/reference_home.dart';
import 'reference/reference_tools.dart';
import 'theme/app_theme.dart';
import 'theme/category_theme.dart';
import 'widgets/category_scenery.dart';
export 'screens/travel_page.dart' show HomePage, LessonPage;
export 'screens/quiz_page.dart';
export 'screens/voice_page.dart';
export 'screens/emergency_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerHyLicenses();
  registerCardPhotoLicenses();
  final store = LearningStore(await SharedPreferences.getInstance());
  if (store.migrated) await store.save();
  runApp(GanpanApp(store: store));
}

class GanpanApp extends StatefulWidget {
  final LearningStore store;
  const GanpanApp({super.key, required this.store});
  @override
  State<GanpanApp> createState() => _GanpanAppState();
}

class _GanpanAppState extends State<GanpanApp> {
  late bool reduce;
  late LocaleController locale;
  final navigator = GlobalKey<NavigatorState>();
  final voice = VoiceService();
  late ReadingPositionStore reading;
  late CategoryThemeController categoryTheme;
  bool showingEmergency = false;
  @override
  void initState() {
    super.initState();
    locale = LocaleController(widget.store.prefs);
    reading = ReadingPositionStore(widget.store.prefs);
    categoryTheme = CategoryThemeController(widget.store.prefs);
    locale.addListener(localeChanged);
    reduce = widget.store.settings['reduceMotion'] == true;
    widget.store.addListener(changed);
  }

  void localeChanged() {
    if (mounted) setState(() {});
  }

  void changed() {
    final next = widget.store.settings['reduceMotion'] == true;
    if (next != reduce && mounted) setState(() => reduce = next);
  }

  @override
  void didUpdateWidget(covariant GanpanApp old) {
    super.didUpdateWidget(old);
    if (old.store != widget.store) {
      locale.removeListener(localeChanged);
      locale.dispose();
      locale = LocaleController(widget.store.prefs)..addListener(localeChanged);
      reading.dispose();
      reading = ReadingPositionStore(widget.store.prefs);
      categoryTheme.dispose();
      categoryTheme = CategoryThemeController(widget.store.prefs);
      old.store.removeListener(changed);
      widget.store.addListener(changed);
      reduce = widget.store.settings['reduceMotion'] == true;
    }
  }

  @override
  void dispose() {
    locale.removeListener(localeChanged);
    locale.dispose();
    widget.store.removeListener(changed);
    reading.dispose();
    categoryTheme.dispose();
    voice.dispose();
    super.dispose();
  }

  Future<void> openEmergency() async {
    if (showingEmergency || navigator.currentState == null) return;
    showingEmergency = true;
    await voice.stop();
    if (mounted) {
      voice.rate = (widget.store.settings['speed'] as num).toDouble();
      voice.volume = (widget.store.settings['volume'] as num).toDouble();
      await navigator.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => ReferenceEmergency(voice: voice),
        ),
      );
    }
    showingEmergency = false;
  }

  @override
  Widget build(BuildContext context) => LocaleScope(
    controller: locale,
    child: MaterialApp(
      navigatorKey: navigator,
      locale: locale.selected,
      supportedLocales: uiLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (locales, supported) =>
          supportedLocale(locales?.firstOrNull),
      onGenerateTitle: (context) => uiKey(context, 'uAppTitle'),
      debugShowCheckedModeBanner: false,
      navigatorObservers: [voiceNavigation],
      theme: ganpanTheme(),
      builder: (context, child) => CategoryThemeScope(
        controller: categoryTheme,
        child: EmergencyAccess(
          open: openEmergency,
          child: ReadingScope(
            store: reading,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                disableAnimations:
                    reduce || MediaQuery.disableAnimationsOf(context),
              ),
              child: CategoryCanvas(
                child: Theme(
                  data: Theme.of(context)
                      .copyWith(scaffoldBackgroundColor: Colors.transparent),
                  child: NavigationInputScope(child: child!),
                ),
              ),
            ),
          ),
        ),
      ),
      home: ReferenceHome(store: widget.store, voice: voice),
    ),
  );
}
