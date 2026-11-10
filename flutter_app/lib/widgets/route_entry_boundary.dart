import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Remembers a recent pointer origin across Navigator routes. Keyboard and
/// semantics activation do not need a pointer origin and remain unaffected.
class NavigationInputScope extends StatefulWidget {
  final Widget child;
  const NavigationInputScope({super.key, required this.child});

  static Offset? capture(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_NavigationInput>()?.state.origin;

  @override
  State<NavigationInputScope> createState() => _NavigationInputState();
}

class _NavigationInputState extends State<NavigationInputScope> {
  Offset? origin;
  Timer? expiry;

  void down(PointerDownEvent event) {
    origin = event.position;
    expiry?.cancel();
    expiry = Timer(kDoubleTapTimeout, () => origin = null);
  }

  @override
  void dispose() {
    expiry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _NavigationInput(
    state: this,
    child: Listener(onPointerDown: down, child: widget.child),
  );
}

class _NavigationInput extends InheritedWidget {
  final _NavigationInputState state;
  const _NavigationInput({required this.state, required super.child});
  @override
  bool updateShouldNotify(_NavigationInput oldWidget) => false;
}

/// Stops a burst aimed at the previous route from activating a new action in
/// the same place. Each repeated down extends the sequence; a quiet double-tap
/// interval or a down elsewhere ends it. No route-wide or fixed-entry lock.
///
/// Filtering happens during hit testing, before the new button's recognizer
/// sees the pointer. Back, keyboard and accessibility actions remain available.
class RouteEntryBoundary extends SingleChildRenderObjectWidget {
  final Offset? entryPoint;
  const RouteEntryBoundary({
    super.key,
    required this.entryPoint,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRouteEntryBoundary(entryPoint);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderProxyBox renderObject,
  ) => (renderObject as _RenderRouteEntryBoundary).entryPoint = entryPoint;
}

class _RenderRouteEntryBoundary extends RenderProxyBox {
  _RenderRouteEntryBoundary(this._entryPoint) : active = _entryPoint != null;
  Offset? _entryPoint;
  bool active;
  Timer? expiry;

  set entryPoint(Offset? value) {
    if (_entryPoint == value) return;
    _entryPoint = value;
    active = value != null;
    expiry?.cancel();
    if (attached && active) extend();
  }

  void release() {
    active = false;
    expiry?.cancel();
  }

  void extend() {
    expiry?.cancel();
    expiry = Timer(kDoubleTapTimeout, release);
  }

  bool near(Offset global) =>
      active && (global - _entryPoint!).distance <= kDoubleTapSlop;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    if (active) extend();
  }

  @override
  void detach() {
    release();
    super.detach();
  }

  @override
  void dispose() {
    expiry?.cancel();
    super.dispose();
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      !near(localToGlobal(position)) &&
      super.hitTestChildren(result, position: position);

  @override
  bool hitTestSelf(Offset position) => near(localToGlobal(position));

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent && active) {
      if (near(event.position)) {
        extend();
      } else {
        release();
      }
    }
  }
}
