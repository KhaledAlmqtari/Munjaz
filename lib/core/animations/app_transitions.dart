import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Centralized iOS-inspired screen transitions and micro-animations.
/// Respects system reduced-motion accessibility preferences.
abstract final class AppTransitions {
  static const Duration pageDuration = Duration(milliseconds: 320);
  static const Duration componentDuration = Duration(milliseconds: 200);
  static const Duration listStagger = Duration(milliseconds: 50);
  static const Curve defaultCurve = Curves.easeOutCubic;

  static bool reduceMotion(BuildContext context) {
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }

  /// Shared Axis with Fade transition for GetX pages
  static CustomTransition get sharedAxisFade => _SharedAxisFadeTransition();

  /// Fade Through transition for tab switching
  static Widget fadeThrough({required Widget child, required Key key}) {
    return AnimatedSwitcher(
      duration: componentDuration,
      switchInCurve: defaultCurve,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (widget, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.98, end: 1.0).animate(animation),
            child: widget,
          ),
        );
      },
      child: KeyedSubtree(key: key, child: child),
    );
  }

  /// Staggered list item entrance
  static Widget staggeredListItem({
    required int index,
    required Widget child,
  }) {
    final delayMs = (index.clamp(0, 8)) * listStagger.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 240 + delayMs),
      curve: defaultCurve,
      builder: (context, value, widgetChild) {
        if (reduceMotion(context)) return widgetChild!;
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: widgetChild,
          ),
        );
      },
      child: child,
    );
  }
}

class _SharedAxisFadeTransition extends CustomTransition {
  @override
  Widget buildTransition(
    BuildContext context,
    Curve? curve,
    Alignment? alignment,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppTransitions.reduceMotion(context)) {
      return child;
    }
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final beginOffset = Offset(isRtl ? -0.06 : 0.06, 0);
    final curved = CurvedAnimation(
      parent: animation,
      curve: curve ?? AppTransitions.defaultCurve,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(begin: beginOffset, end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
