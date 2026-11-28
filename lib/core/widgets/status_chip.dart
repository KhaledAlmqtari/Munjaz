import 'package:flutter/material.dart';
import '../theme/tokens/app_colors.dart';
import '../theme/tokens/app_radii.dart';

enum StatusChipType { copper, purple, olive, success, warning, error, blue }

class StatusChip extends StatelessWidget {
  final String label;
  final StatusChipType type;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;

  const StatusChip({
    super.key,
    required this.label,
    this.type = StatusChipType.copper,
    this.icon,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color primaryColor;
    if (textColor != null) {
      primaryColor = textColor!;
    } else {
      switch (type) {
        case StatusChipType.copper:
          primaryColor = isDark ? AppColors.darkCopper : AppColors.lightCopper;
          break;
        case StatusChipType.purple:
          primaryColor = isDark ? AppColors.aiPurpleDark : AppColors.aiPurpleLight;
          break;
        case StatusChipType.olive:
          primaryColor = isDark ? AppColors.oliveDark : AppColors.oliveLight;
          break;
        case StatusChipType.success:
          primaryColor = isDark ? AppColors.successDark : AppColors.successLight;
          break;
        case StatusChipType.warning:
          primaryColor = isDark ? AppColors.warningDark : AppColors.warningLight;
          break;
        case StatusChipType.error:
          primaryColor = isDark ? AppColors.errorDark : AppColors.errorLight;
          break;
        case StatusChipType.blue:
          primaryColor = isDark ? AppColors.infoBlueDark : AppColors.infoBlueLight;
          break;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor ?? primaryColor.withValues(alpha: 0.12),
        borderRadius: AppRadii.full,
        border: Border.all(color: primaryColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: primaryColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
