import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'learning_store.dart';
import 'voice_navigation.dart';
import 'screens/sign_home.dart';
import 'theme/app_theme.dart';
export 'screens/travel_page.dart' show HomePage, LessonPage;
export 'screens/quiz_page.dart';
export 'screens/voice_page.dart';
export 'screens/emergency_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
  @override
  void initState() {
    super.initState();
    reduce = widget.store.settings['reduceMotion'] == true;
    widget.store.addListener(changed);
  }

  void changed() {
    final next = widget.store.settings['reduceMotion'] == true;
    if (next != reduce && mounted) setState(() => reduce = next);
  }

  @override
  void didUpdateWidget(covariant GanpanApp old) {
    super.didUpdateWidget(old);
    if (old.store != widget.store) {
      old.store.removeListener(changed);
      widget.store.addListener(changed);
      reduce = widget.store.settings['reduceMotion'] == true;
    }
  }

  @override
  void dispose() {
    widget.store.removeListener(changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ganpan · Korean, around you',
    debugShowCheckedModeBanner: false,
    navigatorObservers: [voiceNavigation],
    theme: ganpanTheme(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduce || MediaQuery.disableAnimationsOf(context),
      ),
      child: child!,
    ),
    home: SignHome(store: widget.store),
  );
}
