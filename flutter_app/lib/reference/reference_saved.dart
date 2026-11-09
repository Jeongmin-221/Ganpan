import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../l10n/localization.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import '../widgets/translation_credit.dart';
import 'reference_widgets.dart';

/// Inline access to the existing TravelStore. No second phrase repository.
class SavedExpressions extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onTranslate;
  const SavedExpressions({
    super.key,
    required this.store,
    required this.voice,
    required this.onTranslate,
  });
  @override
  State<SavedExpressions> createState() => _SavedExpressionsState();
}

class _SavedExpressionsState extends State<SavedExpressions> {
  late var book = TravelStore(widget.store.prefs, legacy: widget.store);
  final deleting = <String>{};
  Future<void> remove(SavedPhrase phrase) async {
    if (deleting.contains(phrase.id)) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        scrollable: true,
        title: Text(uiKey(dialog, 'qDeleteConfirm')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(phrase.ko),
            const SizedBox(height: 12),
            Text(uiKey(dialog, 'qDeleteBody')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(rLabel(dialog, 'Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(uiKey(dialog, 'qDelete')),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() => deleting.add(phrase.id));
    final removed = await book.removeSaved(phrase.id);
    if (!mounted) return;
    setState(() => deleting.remove(phrase.id));
    if (!removed) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(uiKey(context, 'qDeleteFailed'))));
    }
  }

  @override
  void didUpdateWidget(covariant SavedExpressions oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A translator route may have saved through another instance of the same
    // repository while this tab stayed mounted in the root IndexedStack.
    book.dispose();
    book = TravelStore(widget.store.prefs, legacy: widget.store);
  }

  @override
  void dispose() {
    book.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: book,
    builder: (context, _) => ListView(
      key: const PageStorageKey('saved-expressions'),
      padding: const EdgeInsets.all(20),
      children: [
        if (book.warning != null) Rt(book.warning!, size: 13, color: R.red),
        if (book.saved.isEmpty)
          RSurface(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Ri('bookmark', size: 32, color: R.blue),
                const SizedBox(height: 12),
                const Rt('No saved translations yet.', align: TextAlign.center),
                const SizedBox(height: 6),
                const Rt(
                  'Save a translation to find it here.',
                  size: 13,
                  color: R.muted,
                  align: TextAlign.center,
                ),
                const SizedBox(height: 16),
                RButton(
                  onTap: widget.onTranslate,
                  child: const Rt('Open translator', color: Colors.white),
                ),
              ],
            ),
          ),
        for (final phrase in book.saved) ...[
          RSurface(
            key: ValueKey('saved-expression-${phrase.id}'),
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Rt(
                        phrase.ko,
                        raw: true,
                        size: 21,
                        weight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      key: ValueKey('delete-saved-${phrase.id}'),
                      tooltip: uiKey(context, 'qDeleteSaved'),
                      style: IconButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: deleting.contains(phrase.id)
                          ? null
                          : () => remove(phrase),
                      icon: const Ri('delete', size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Rt(phrase.en, raw: true, size: 15, weight: FontWeight.w400),
                TranslationCredit.forPhrase(phrase),
                Row(
                  children: [
                    rIconButton(
                      'audio',
                      () => widget.voice.say(phrase.ko),
                      label: 'Listen',
                      color: R.soft,
                      foreground: R.blue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RButton(
                        selected: book.state(phrase.id)['learned'] == true,
                        color: R.soft,
                        label: 'Mark as learned',
                        onTap: () =>
                            book.mark(phrase.id, learned: true, review: false),
                        child: const Rt(
                          'Mark as learned',
                          color: R.blue,
                          size: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    ),
  );
}
