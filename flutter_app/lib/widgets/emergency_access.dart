import 'package:flutter/widgets.dart';

/// The app owns one emergency route and voice service, including nested tabs.
class EmergencyAccess extends InheritedWidget {
  final VoidCallback open;
  const EmergencyAccess({super.key, required this.open, required super.child});
  static VoidCallback? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EmergencyAccess>()?.open;
  @override
  bool updateShouldNotify(EmergencyAccess oldWidget) => open != oldWidget.open;
}
