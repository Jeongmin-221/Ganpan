import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import 'reference_widgets.dart';

/// The same ordered three-step language on Home, Learn and the lesson.
class LessonPhaseFlow extends StatelessWidget {
  final int current;
  final Set<int> completed;
  final String keyPrefix;
  final ValueChanged<int>? onSelect;
  const LessonPhaseFlow({
    super.key,
    required this.current,
    required this.completed,
    required this.keyPrefix,
    this.onSelect,
  });
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      for (var i = 0; i < 3; i++) ...[
        if (i > 0)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 3),
            child: Ri('right', size: 14, color: R.muted),
          ),
        Expanded(
          child: Semantics(
            key: ValueKey('$keyPrefix-$i'),
            container: true,
            selected: current == i,
            label: rStepLabel(context, i),
            hint: uiKey(
              context,
              completed.contains(i)
                  ? 'sReadComplete'
                  : current == i
                  ? 'cInProgress'
                  : 'cNotStarted',
            ),
            child: RButton(
              selected: current == i,
              onTap: onSelect == null ? null : () => onSelect!(i),
              color: current == i
                  ? R.blue
                  : Colors.white.withValues(alpha: .75),
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 8),
              radius: 14,
              child: ExcludeSemantics(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ri(
                      completed.contains(i) ? 'check' : R.stepIcons[i],
                      size: 19,
                      color: current == i ? Colors.white : R.muted,
                    ),
                    const SizedBox(height: 3),
                    Rt(
                      rStepLabel(context, i),
                      raw: true,
                      size: 11,
                      align: TextAlign.center,
                      color: current == i ? Colors.white : R.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ],
  );
}
