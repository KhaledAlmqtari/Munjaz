import 'package:flutter/material.dart';
import '../theme/tokens/app_colors.dart';
import '../theme/tokens/app_radii.dart';
import 'munjiz_bottom_nav_bar.dart';

class ConfirmDialog {
  static Future<bool> show({
    required BuildContext context,
    required String title,
    required String message,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    bool isDestructive = false,
  }) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.lg),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 18,
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            fontSize: 14,
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              cancelText,
              style: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isDestructive
                  ? (isDark ? AppColors.errorDark : AppColors.errorLight)
                  : (isDark ? AppColors.darkCopper : AppColors.lightCopper),
              foregroundColor: Colors.white,
              shape: const RoundedRectangleBorder(borderRadius: AppRadii.full),
            ),
            child: Text(confirmText, style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    return res ?? false;
  }
}

class ResponsiveScaffold extends StatelessWidget {
  final PreferredSizeWidget? appBar;
  final String? title;
  final List<Widget>? actions;
  final Widget body;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final bool safeArea;
  final bool showBottomNav;

  const ResponsiveScaffold({
    super.key,
    this.appBar,
    this.title,
    this.actions,
    required this.body,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.safeArea = true,
    this.showBottomNav = true,
  });

  static Future<bool> confirm({
    required BuildContext context,
    required String title,
    required String content,
    String confirmText = 'تأكيد',
    String cancelText = 'إلغاء',
    bool isDestructive = false,
  }) {
    return ConfirmDialog.show(
      context: context,
      title: title,
      message: content,
      confirmText: confirmText,
      cancelText: cancelText,
      isDestructive: isDestructive,
    );
  }

  @override
  Widget build(BuildContext context) {
    PreferredSizeWidget? resolvedAppBar = appBar;
    if (resolvedAppBar == null && title != null) {
      resolvedAppBar = AppBar(
        title: Text(title!),
        centerTitle: true,
        actions: actions,
      );
    }

    Widget content = body;
    if (safeArea) {
      content = SafeArea(child: content);
    }

    return Scaffold(
      appBar: resolvedAppBar,
      body: content,
      bottomNavigationBar: bottomNavigationBar ?? (showBottomNav ? const MunjizBottomNavBar() : null),
      floatingActionButton: floatingActionButton,
    );
  }
}
