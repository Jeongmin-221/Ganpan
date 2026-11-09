import 'package:flutter/material.dart';

import '../theme/cozy_tokens.dart';
import 'stable_icon.dart';

/// The app owns one emergency route and voice service, including nested tabs.
class EmergencyAccess extends InheritedWidget {
  final VoidCallback open;
  const EmergencyAccess({super.key, required this.open, required super.child});
  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EmergencyAccess>()?.open;
  @override
  bool updateShouldNotify(EmergencyAccess oldWidget) => open != oldWidget.open;
}

/// One reserved header action on both current and preserved detail routes.
class EmergencyHelpButton extends StatelessWidget {
  final String label;
  const EmergencyHelpButton({super.key, required this.label});
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: EmergencyAccess.of(context),
    child: OutlinedButton(
      onPressed: EmergencyAccess.of(context),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(76, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        foregroundColor: CozyColors.danger,
        backgroundColor: CozyColors.dangerSoft,
        side: const BorderSide(color: CozyColors.dangerOutline),
        shape: const StadiumBorder(),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Ri('phone', color: CozyColors.danger, size: 16),
          SizedBox(width: 6),
          Text(
            'SOS',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    ),
  );
}
