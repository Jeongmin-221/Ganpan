import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';
import 'learning_store.dart';
import 'voice_service.dart';
import 'screens/sign_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    GanpanApp(store: LearningStore(await SharedPreferences.getInstance())),
  );
}

const ink = Color(0xff17324d);
const blue = Color(0xff2878c8);
const categoryIcons = [
  Icons.restaurant_rounded,
  Icons.train_rounded,
  Icons.hotel_rounded,
  Icons.shopping_bag_rounded,
  Icons.explore_rounded,
  Icons.waving_hand_rounded,
];

class GanpanApp extends StatelessWidget {
  final LearningStore store;
  const GanpanApp({super.key, required this.store});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ganpan · Korean for your trip',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: blue),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: Color(0xffeaf3fb),
      ),
      scaffoldBackgroundColor: const Color(0xfff5f7fa),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xfff5f7fa),
        foregroundColor: ink,
        centerTitle: false,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(48, 50)),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
        headlineSmall: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: ink),
      ),
    ),
    home: SignHome(store: store),
  );
}

Widget panel(Widget child, {Color color = Colors.white}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(22),
  ),
  child: child,
);
Widget gap([double height = 16]) => SizedBox(height: height);
Widget heading(String text) => Padding(
  padding: const EdgeInsets.only(top: 24, bottom: 12),
  child: Text(
    text,
    style: const TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
  ),
);

class HomePage extends StatefulWidget {
  final LearningStore store;
  const HomePage({super.key, required this.store});
  @override
  State<HomePage> createState() => _HomeState();
}

class _HomeState extends State<HomePage> {
  final voice = VoiceService();
  int tab = 0;
  LearningStore get store => widget.store;
  void open(Widget page) {
    voice.stop();
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  void dispose() {
    voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        title: const Text(
          '간  ganpan.',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Emergency help',
            onPressed: () => open(EmergencyPage(voice: voice)),
            icon: const Icon(Icons.sos_rounded, color: Color(0xffbd4238)),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
            children: [
              if (store.warning != null)
                panel(Text(store.warning!), color: const Color(0xffffedd3)),
              if (tab == 0) ...home(),
              if (tab == 1) ...review(),
              if (tab == 2) ...progress(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            label: 'Review',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_rounded),
            label: 'Progress',
          ),
        ],
      ),
    ),
  );
  List<Widget> home() => [
    const Text(
      'YOUR TRIP, ONE WORD AT A TIME',
      style: TextStyle(
        fontSize: 11,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
        color: blue,
      ),
    ),
    gap(8),
    const Text(
      'Korean,\naround you.',
      style: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        height: 1.13,
        color: ink,
      ),
    ),
    gap(10),
    const Text(
      'Small lessons for everyday moments in Korea.',
      style: TextStyle(color: Colors.blueGrey),
    ),
    gap(22),
    panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_stories_rounded, color: Colors.white),
              SizedBox(width: 10),
              Flexible(
                child: Text(
                  'TODAY’S LITTLE ADVENTURE',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
          gap(20),
          const Text(
            'Your first day in Korea',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          gap(8),
          const Text(
            'Coffee, a meal, and finding your way.\n10 useful words · about 3 minutes',
            style: TextStyle(color: Color(0xffcadff1), height: 1.6),
          ),
          gap(20),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: ink,
              minimumSize: const Size(double.infinity, 52),
            ),
            onPressed: () => open(
              LessonPage(
                store: store,
                voice: voice,
                items: words.take(10).toList(),
              ),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text('Start learning')),
                Icon(Icons.arrow_forward_rounded),
              ],
            ),
          ),
        ],
      ),
      color: ink,
    ),
    gap(),
    panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              const Text(
                'Your vocabulary',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text('${store.known} / ${words.length} memorized'),
            ],
          ),
          gap(12),
          LinearProgressIndicator(
            value: store.known / words.length,
            borderRadius: BorderRadius.circular(8),
          ),
          gap(8),
          Text(
            '${store.review.length} words ready for review',
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    ),
    heading('Explore by situation'),
    LayoutBuilder(
      builder: (context, c) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: List.generate(categories.length, (i) {
          final cat = categories[i];
          final items = words.where((w) => w.category == cat).toList();
          return SizedBox(
            width: (c.maxWidth - 12) / 2,
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: Colors.white,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () =>
                    open(LessonPage(store: store, voice: voice, items: items)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(categoryIcons[i], color: blue),
                      gap(),
                      Text(
                        cat,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      gap(4),
                      Text(
                        '${items.length} words',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    ),
    heading('Practice & travel tools'),
    tool(
      Icons.quiz_outlined,
      'Word quiz',
      'Check what you remember',
      () => open(QuizPage(store: store, items: words)),
    ),
    tool(
      Icons.mic_none_rounded,
      'Pronunciation practice',
      'Listen, speak, compare the text',
      () => open(VoicePage(voice: voice)),
    ),
    tool(
      Icons.translate_rounded,
      'Voice interpreter',
      'Speech input · translation unavailable',
      () => open(VoicePage(voice: voice, interpreter: true)),
    ),
    tool(
      Icons.health_and_safety_outlined,
      'Emergency help',
      '112 police · 119 fire & ambulance',
      () => open(EmergencyPage(voice: voice)),
    ),
  ];
  Widget tool(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => Card(
    elevation: 0,
    color: Colors.white,
    child: ListTile(
      minVerticalPadding: 12,
      leading: Icon(icon, color: blue),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
  List<Widget> review() => [
    const Text(
      'A little refresher',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: ink),
    ),
    gap(),
    Text('${store.review.length} words to revisit'),
    gap(),
    if (store.review.isEmpty)
      panel(
        const Text(
          'Nothing to review yet. Mark a word “Review again” during a lesson, or try a quiz.',
        ),
      )
    else ...[
      FilledButton(
        onPressed: () =>
            open(LessonPage(store: store, voice: voice, items: store.review)),
        child: const Text('Start review'),
      ),
      gap(),
      OutlinedButton(
        onPressed: () => open(QuizPage(store: store, items: store.review)),
        child: const Text('Quiz these words'),
      ),
      gap(),
      ...store.review.map(
        (w) => ListTile(
          title: Text(w.ko),
          subtitle: Text(w.en),
          trailing: Text(w.category),
        ),
      ),
    ],
  ];
  List<Widget> progress() => [
    const Text(
      'Your little milestones',
      style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: ink),
    ),
    gap(),
    panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${store.known} words memorized',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          gap(),
          LinearProgressIndicator(value: store.known / words.length),
          gap(),
          Text(
            '${store.review.length} to review · ${store.quizzes.length} quizzes completed',
          ),
          gap(8),
          const Text(
            'Saved on this device. Removing app data deletes your progress.',
            style: TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    ),
    heading('By situation'),
    ...categories.map((c) {
      final list = words.where((w) => w.category == c);
      final n = list.where((w) => store.marks[w.id] == 'known').length;
      return ListTile(
        title: Text(c),
        subtitle: LinearProgressIndicator(value: n / list.length),
        trailing: Text('$n / ${list.length}'),
      );
    }),
    heading('Recent quizzes'),
    if (store.quizzes.isEmpty)
      const Text('Your first quiz result will appear here.'),
    ...store.quizzes.reversed
        .take(10)
        .map(
          (q) => ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: Text('${q['correct']} / ${q['total']} correct'),
            subtitle: Text((q['date'] as String).split('T').first),
          ),
        ),
  ];
}

class LessonPage extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final List<Word> items;
  const LessonPage({
    super.key,
    required this.store,
    required this.voice,
    required this.items,
  });
  @override
  State<LessonPage> createState() => _LessonState();
}

class _LessonState extends State<LessonPage> {
  int index = 0;
  bool revealed = false, saving = false;
  @override
  void dispose() {
    widget.voice.stop();
    super.dispose();
  }

  Future<void> mark(String value) async {
    if (saving) return;
    setState(() => saving = true);
    await widget.voice.stop();
    await widget.store.mark(widget.items[index].id, value);
    if (!mounted) return;
    setState(() {
      index++;
      revealed = false;
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = index >= widget.items.length;
    final w = done ? widget.items.last : widget.items[index];
    return Scaffold(
      appBar: AppBar(
        title: Text(
          done
              ? 'Lesson complete'
              : '${w.category} · ${index + 1} of ${widget.items.length}',
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              LinearProgressIndicator(value: index / widget.items.length),
              gap(24),
              if (done) ...[
                const Icon(
                  Icons.task_alt_rounded,
                  size: 72,
                  color: Color(0xff2c7a55),
                ),
                gap(),
                const Text(
                  'A little win today.',
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  textAlign: TextAlign.center,
                ),
                gap(),
                Text(
                  '${widget.items.length} words practiced. Your progress is saved on this device.',
                  textAlign: TextAlign.center,
                ),
                gap(),
                if (widget.store.warning != null) Text(widget.store.warning!),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to home'),
                ),
              ] else ...[
                panel(
                  Column(
                    children: [
                      Text(
                        w.category.toUpperCase(),
                        style: const TextStyle(
                          letterSpacing: 1.5,
                          fontSize: 11,
                          color: blue,
                        ),
                      ),
                      gap(36),
                      Text(
                        w.ko,
                        style: const TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      gap(),
                      Text(
                        w.roman,
                        style: const TextStyle(color: Colors.blueGrey),
                      ),
                      gap(24),
                      OutlinedButton.icon(
                        onPressed: () => widget.voice.say(w.ko),
                        icon: const Icon(Icons.volume_up_outlined),
                        label: const Text('Listen'),
                      ),
                      gap(),
                      if (!revealed)
                        FilledButton(
                          onPressed: () => setState(() => revealed = true),
                          child: const Text('Reveal meaning'),
                        )
                      else ...[
                        Text(
                          w.en,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        gap(24),
                        Text(
                          w.example,
                          style: const TextStyle(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        gap(8),
                        Text(w.translation, textAlign: TextAlign.center),
                        TextButton.icon(
                          onPressed: () => widget.voice.say(w.example),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Listen to sentence'),
                        ),
                      ],
                      gap(16),
                    ],
                  ),
                ),
                gap(),
                ListenableBuilder(
                  listenable: widget.voice,
                  builder: (_, _) => Text(
                    widget.voice.status,
                    style: const TextStyle(
                      color: Colors.blueGrey,
                      fontSize: 12,
                    ),
                  ),
                ),
                gap(20),
                if (revealed) ...[
                  FilledButton.icon(
                    onPressed: saving ? null : () => mark('known'),
                    icon: const Icon(Icons.check),
                    label: const Text('I know this'),
                  ),
                  gap(10),
                  OutlinedButton.icon(
                    onPressed: saving ? null : () => mark('review'),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Review again'),
                  ),
                ],
                gap(),
                const Text(
                  'You can leave at any time. Completed word marks are saved.',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class QuizPage extends StatefulWidget {
  final LearningStore store;
  final List<Word> items;
  const QuizPage({super.key, required this.store, required this.items});
  @override
  State<QuizPage> createState() => _QuizState();
}

class _QuizState extends State<QuizPage> {
  late List<Question> questions;
  int index = 0, correct = 0;
  String? answer;
  bool saving = false;
  final missed = <Word>[];
  @override
  void initState() {
    super.initState();
    reset(widget.items);
  }

  void reset(List<Word> items) {
    final random = Random();
    questions = (items.toList()..shuffle(random))
        .take(10)
        .map((w) => Question(w, random))
        .toList();
    index = 0;
    correct = 0;
    answer = null;
    missed.clear();
  }

  Future<void> next() async {
    if (saving) return;
    if (index == questions.length - 1) {
      setState(() => saving = true);
      await widget.store.recordQuiz(
        correct,
        questions.length,
        missed.map((w) => w.id).toList(),
      );
      if (!mounted) return;
    }
    setState(() {
      index++;
      answer = null;
      saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = index >= questions.length;
    final q = done ? questions.last : questions[index];
    return Scaffold(
      appBar: AppBar(title: const Text('Word quiz')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (done) ...[
                const Icon(Icons.emoji_events_outlined, size: 72, color: blue),
                gap(),
                Text(
                  '$correct / ${questions.length} correct',
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                gap(),
                Text(
                  widget.store.warning ??
                      'Result saved. Missed words were added to review.',
                ),
                gap(),
                if (missed.isNotEmpty)
                  FilledButton(
                    onPressed: () {
                      final retry = missed.toList();
                      setState(() => reset(retry));
                    },
                    child: const Text('Retry missed questions'),
                  ),
                gap(),
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to home'),
                ),
              ] else ...[
                Text(
                  'QUESTION ${index + 1} / ${questions.length}',
                  style: const TextStyle(color: blue, letterSpacing: 1.4),
                ),
                gap(),
                LinearProgressIndicator(value: index / questions.length),
                gap(24),
                panel(
                  Column(
                    children: [
                      const Text('What does this word mean?'),
                      gap(24),
                      Text(
                        q.word.ko,
                        style: const TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      gap(20),
                    ],
                  ),
                ),
                gap(20),
                ...q.options.map(
                  (o) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        backgroundColor: answer != null && q.isCorrect(o)
                            ? const Color(0xffddf3e8)
                            : answer == o
                            ? const Color(0xffffe4df)
                            : Colors.white,
                      ),
                      onPressed: answer != null
                          ? null
                          : () {
                              setState(() {
                                answer = o;
                                if (q.isCorrect(o)) {
                                  correct++;
                                } else {
                                  missed.add(q.word);
                                }
                              });
                            },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(o, style: const TextStyle(color: ink)),
                      ),
                    ),
                  ),
                ),
                if (answer != null) ...[
                  gap(),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      q.isCorrect(answer!)
                          ? 'Correct!'
                          : 'Not quite. Correct answer: ${q.word.en}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  gap(),
                  FilledButton(
                    onPressed: saving ? null : next,
                    child: Text(
                      index == questions.length - 1
                          ? 'See results'
                          : 'Next question',
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class VoicePage extends StatefulWidget {
  final VoiceService voice;
  final bool interpreter;
  const VoicePage({super.key, required this.voice, this.interpreter = false});
  @override
  State<VoicePage> createState() => _VoiceState();
}

class _VoiceState extends State<VoicePage> {
  String selected = words.first.id, language = 'ko';
  @override
  void initState() {
    super.initState();
    widget.voice.transcript = '';
    widget.voice.status = 'Tap the microphone when you are ready.';
  }

  @override
  void dispose() {
    widget.voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.voice,
    builder: (context, _) {
      final voice = widget.voice;
      final w = wordById(selected);
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.interpreter ? 'Voice interpreter' : 'Pronunciation practice',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.interpreter) ...[
                  panel(
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: blue),
                        SizedBox(height: 12),
                        Text(
                          'Translation unavailable',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'A translation API and secure backend are not configured. You can transcribe Korean or English below. No translated result will be generated.',
                        ),
                      ],
                    ),
                  ),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: language,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Speech input language',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ko',
                        child: Text('Korean → English (unavailable)'),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text('English → Korean (unavailable)'),
                      ),
                    ],
                    onChanged: voice.listening || voice.busy
                        ? null
                        : (v) {
                            voice.stop();
                            setState(() {
                              language = v!;
                              voice.transcript = '';
                            });
                          },
                  ),
                ] else ...[
                  const Text(
                    'Listen. Say it. Compare.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  gap(),
                  const Text(
                    'This compares recognized text with the sentence. It does not measure pronunciation accuracy. Spacing and punctuation are ignored.',
                  ),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Practice word',
                    ),
                    items: words
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(
                              '${w.ko} · ${w.en}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: voice.listening || voice.busy
                        ? null
                        : (v) {
                            voice.stop();
                            setState(() {
                              selected = v!;
                              voice.transcript = '';
                            });
                          },
                  ),
                  gap(),
                  panel(
                    Column(
                      children: [
                        Text(
                          w.example,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        gap(),
                        Text(w.translation, textAlign: TextAlign.center),
                        gap(),
                        OutlinedButton.icon(
                          onPressed: voice.busy
                              ? null
                              : () => voice.say(w.example),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Listen first'),
                        ),
                      ],
                    ),
                  ),
                ],
                gap(20),
                const Text(
                  'Microphone audio may be processed by your device’s speech provider. Internet and permission may be required.',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
                gap(),
                FilledButton.icon(
                  onPressed: voice.busy
                      ? null
                      : voice.listening
                      ? () => voice.stop()
                      : () =>
                            voice.listen(widget.interpreter ? language : 'ko'),
                  icon: Icon(voice.listening ? Icons.stop : Icons.mic_none),
                  label: Text(
                    voice.busy
                        ? 'Preparing…'
                        : voice.listening
                        ? 'Stop microphone'
                        : 'Start microphone',
                  ),
                ),
                gap(),
                Semantics(liveRegion: true, child: Text(voice.status)),
                heading('Recognized text'),
                panel(
                  Text(
                    voice.transcript.isEmpty
                        ? 'Your speech will appear here.'
                        : voice.transcript,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                if (!widget.interpreter && voice.transcript.isNotEmpty) ...[
                  heading('Text comparison'),
                  Text(
                    normalizeSpeech(voice.transcript) ==
                            normalizeSpeech(w.example)
                        ? 'The recognized text matches the target sentence.'
                        : 'The recognized text differs. Listen again and try once more.',
                  ),
                  gap(),
                  Text('Target: ${w.example}'),
                  Text('Recognized: ${voice.transcript}'),
                ],
                if (widget.interpreter) ...[
                  heading('Translation'),
                  panel(
                    const Text(
                      'Unavailable — no translation service connected.',
                    ),
                  ),
                  gap(),
                  const Text(
                    'For essential phrases, use a lesson or the emergency phrasebook.',
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}

class EmergencyPage extends StatelessWidget {
  final VoiceService voice;
  const EmergencyPage({super.key, required this.voice});
  Future<void> confirm(
    BuildContext context,
    String number,
    String label,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('$label · $number'),
        content: Text(
          'You are about to open the phone dialer for $number in Korea. Confirm the number before calling.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Open dialer · $number'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: number));
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No phone dialer available. Dial $number manually in Korea.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Cannot open a phone dialer. Dial $number manually in Korea.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) voice.stop();
    },
    child: Scaffold(
      appBar: AppBar(title: const Text('Emergency help')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Help when it matters.',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              gap(),
              const Text(
                'Emergency numbers in South Korea. When connected, say “English please” or “Interpreter please”.',
              ),
              gap(24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffbd4238),
                ),
                onPressed: () => confirm(context, '112', 'Police'),
                icon: const Icon(Icons.local_police_outlined),
                label: const Text('112 · Police'),
              ),
              gap(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffbd4238),
                ),
                onPressed: () => confirm(context, '119', 'Fire & ambulance'),
                icon: const Icon(Icons.emergency_outlined),
                label: const Text('119 · Fire & ambulance'),
              ),
              heading('Show or speak these phrases'),
              ...const [
                ('도와주세요.', 'Please help me.'),
                ('경찰을 불러 주세요.', 'Please call the police.'),
                ('구급차를 불러 주세요.', 'Please call an ambulance.'),
                ('아파요.', 'I am hurt / sick.'),
                ('한국어를 못해요.', 'I cannot speak Korean.'),
                ('영어 통역이 필요해요.', 'I need an English interpreter.'),
              ].map(
                (p) => Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.$1,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        gap(8),
                        Text(p.$2),
                        TextButton.icon(
                          onPressed: () => voice.say(p.$1),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Play Korean'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: voice,
                builder: (_, _) => Text(
                  voice.status,
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              ),
              gap(),
              const Text(
                'Source: Korea Tourism Organization · VISITKOREA. Phone calls require a supported device and service.',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
