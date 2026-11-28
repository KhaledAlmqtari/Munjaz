import 'package:flutter/material.dart';
import '../theme/tokens/app_colors.dart';
import '../theme/tokens/app_radii.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final BorderSide? border;
  final bool glow;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.color,
    this.border,
    this.glow = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Widget cardWidget = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (isDark ? AppColors.darkCard : AppColors.lightCard),
        borderRadius: AppRadii.lg,
        border: Border.fromBorderSide(
          border ?? BorderSide(
            color: glow
                ? (isDark ? AppColors.darkCopper.withValues(alpha: 0.3) : AppColors.lightCopper.withValues(alpha: 0.3))
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: glow ? 1.5 : 1,
          ),
        ),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: (isDark ? AppColors.darkCopper : AppColors.lightCopper).withValues(alpha: 0.08),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: AppRadii.lg,
        child: cardWidget,
      );
    }

    return cardWidget;
  }
}
