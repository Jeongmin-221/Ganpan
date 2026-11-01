import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/travel_catalog.dart';
import 'cozy_tokens.dart';
import 'scenery_palette.dart';

/// One source for scenery, category identity and its supporting surface colors.
/// This visual selection never changes a vocabulary or sign filter.
class CategoryVisual {
  final TravelCategory category;
  final Color accent, soft;
  const CategoryVisual(this.category, this.accent, this.soft);
  String get id => category.id;
  String get asset => 'assets/learning_scenes/$id.svg';
  String layerAsset(String layer) =>
      'assets/learning_scenes/layers/$id-$layer.svg';
  SceneryPalette get scenery => sceneryPalettes[id]!;
  Color get canvas => Color.lerp(CozyColors.cream, soft, .38)!;
}

abstract final class CategoryVisuals {
  static const accents = [
    Color(0xff944d34),
    Color(0xff77591b),
    Color(0xff315f86),
    Color(0xff834b78),
    Color(0xff65508e),
    CozyColors.primary,
    Color(0xff536d36),
    Color(0xff8a5137),
  ];
  static const tints = [
    CozyColors.peach,
    CozyColors.yellow,
    Color(0xffe2eef8),
    Color(0xfff2e6f1),
    Color(0xffeae5f5),
    CozyColors.mint,
    Color(0xffe6efd9),
    Color(0xfff9e7d9),
  ];
  static final all = List<CategoryVisual>.unmodifiable([
    for (var i = 0; i < travelCategories.length; i++)
      CategoryVisual(travelCategories[i], accents[i], tints[i]),
  ]);
  static CategoryVisual forId(String? id) =>
      all.where((visual) => visual.id == id).firstOrNull ?? all.first;
  static bool contains(String id) => all.any((visual) => visual.id == id);
}

class CategoryThemeController extends ChangeNotifier {
  static const key = 'ganpan.visual.category.v1';
  final SharedPreferences prefs;
  late CategoryVisual _visual;
  CategoryVisual get visual => _visual;
  bool saveFailed = false, _disposed = false;
  int _revision = 0;
  Future<void> _writes = Future.value();

  CategoryThemeController(this.prefs) {
    // A missing, malformed or removed category is optional presentation state.
    // Preserve the raw value until the user makes a valid explicit selection.
    final saved = prefs.get(key);
    _visual = CategoryVisuals.forId(saved is String ? saved : null);
  }

  Future<bool> select(String id) {
    if (!CategoryVisuals.contains(id)) return Future.value(false);
    if (_visual.id == id && !saveFailed && prefs.get(key) == id) {
      return _writes.then((_) => !saveFailed);
    }
    _visual = CategoryVisuals.forId(id);
    saveFailed = false;
    final revision = ++_revision;
    var ok = false;
    // SharedPreferences writes cannot be cancelled. Serialize them so an older
    // native completion cannot overwrite the last rapidly swiped selection.
    _writes = _writes.then((_) async {
      try {
        ok = await prefs.setString(key, id);
      } catch (_) {
        ok = false;
      }
      if (!_disposed && revision == _revision && saveFailed == ok) {
        saveFailed = !ok;
        notifyListeners();
      }
    });
    if (!_disposed) notifyListeners();
    return _writes.then((_) => ok);
  }

  Future<void> get pendingWrites => _writes;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class CategoryThemeScope extends InheritedNotifier<CategoryThemeController> {
  const CategoryThemeScope({
    super.key,
    required CategoryThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static CategoryThemeController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CategoryThemeScope>()?.notifier;
  static CategoryThemeController? watch(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CategoryThemeScope>()
      ?.notifier;
  static CategoryVisual visualOf(BuildContext context) =>
      watch(context)?.visual ?? CategoryVisuals.all.first;
}
