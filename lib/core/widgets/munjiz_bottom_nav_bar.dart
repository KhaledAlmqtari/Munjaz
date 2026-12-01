import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/routes/route_names.dart';
import '../../features/client_dashboard/presentation/controllers/client_dashboard_controller.dart';
import '../storage/local_preferences.dart';
import '../theme/tokens/app_colors.dart';

/// MunjizBottomNavBar - شريط التنقل السفلي الموحد لجميع صفحات التطبيق
///
/// يتكيف تلقائياً مع دور المستخدم (عميل / مستقل / مشرف)
/// ويسمح بالعودة للرئيسية أو الانتقال السريع من أي شاشة داخلية
/// دون تراكم الشاشات فوق بعضها.
class MunjizBottomNavBar extends StatelessWidget {
  final int? forcedIndex;

  const MunjizBottomNavBar({super.key, this.forcedIndex});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryCopper = isDark ? AppColors.darkCopper : AppColors.lightCopper;
    final role = (LocalPreferences.userRole ?? 'client').toLowerCase().trim();
    final currentRoute = Get.currentRoute;

    if (role == 'freelancer') {
      final idx = forcedIndex ?? _freelancerIndex(currentRoute);
      return BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: primaryCopper,
        unselectedItemColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.dashboard_rounded), label: 'home'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.explore_outlined), label: 'opportunities'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.view_kanban_outlined), label: 'tasks'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline_rounded), label: 'chat'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline_rounded), label: 'my_profile'.tr),
        ],
        onTap: (index) => _onFreelancerTap(index, currentRoute),
      );
    }

    if (role == 'admin') {
      final idx = forcedIndex ?? _adminIndex(currentRoute);
      return BottomNavigationBar(
        currentIndex: idx,
        selectedItemColor: primaryCopper,
        unselectedItemColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
        backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
        type: BottomNavigationBarType.fixed,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.dashboard_rounded), label: 'home'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.manage_accounts_outlined), label: 'management'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.monitor_heart_outlined), label: 'agents'.tr),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline_rounded), label: 'profile'.tr),
        ],
        onTap: (index) => _onAdminTap(index, currentRoute),
      );
    }

    // الافتراضي: صاحب المشروع (Client)
    final idx = forcedIndex ?? _clientIndex(currentRoute);
    return BottomNavigationBar(
      currentIndex: idx,
      selectedItemColor: primaryCopper,
      unselectedItemColor: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
      backgroundColor: isDark ? AppColors.darkCard : AppColors.lightCard,
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: [
        BottomNavigationBarItem(icon: const Icon(Icons.home_filled), label: 'home'.tr),
        BottomNavigationBarItem(icon: const Icon(Icons.folder_open_rounded), label: 'projects'.tr),
        BottomNavigationBarItem(icon: const Icon(Icons.add_circle_outline_rounded), label: 'new_project'.tr),
        BottomNavigationBarItem(icon: const Icon(Icons.chat_bubble_outline_rounded), label: 'messages'.tr),
        BottomNavigationBarItem(icon: const Icon(Icons.person_outline_rounded), label: 'profile'.tr),
      ],
      onTap: (index) => _onClientTap(index, currentRoute),
    );
  }

  int _freelancerIndex(String route) {
    if (route == RouteNames.opportunities || route == RouteNames.opportunityDetails) return 1;
    if (route == RouteNames.taskBoard || route == RouteNames.taskDetails) return 2;
    if (route == RouteNames.projectChat) return 3;
    if (route == RouteNames.freelancerProfileSetup || route == RouteNames.profileSettings) return 4;
    return 0;
  }

  void _onFreelancerTap(int index, String currentRoute) {
    if (index == 0) {
      Get.offAllNamed(RouteNames.freelancerDashboard);
      return;
    }
    final target = switch (index) {
      1 => RouteNames.opportunities,
      2 => RouteNames.taskBoard,
      3 => RouteNames.projectChat,
      4 => RouteNames.freelancerProfileSetup,
      _ => RouteNames.freelancerDashboard,
    };
    if (currentRoute == target) return;
    if (currentRoute == RouteNames.freelancerDashboard) {
      Get.toNamed(target);
    } else {
      Get.offNamed(target);
    }
  }

  int _adminIndex(String route) {
    if (route == RouteNames.adminManagement) return 1;
    if (route == RouteNames.adminAgentMonitoring) return 2;
    if (route == RouteNames.profileSettings) return 3;
    return 0;
  }

  void _onAdminTap(int index, String currentRoute) {
    if (index == 0) {
      Get.offAllNamed(RouteNames.adminDashboard);
      return;
    }
    final target = switch (index) {
      1 => RouteNames.adminManagement,
      2 => RouteNames.adminAgentMonitoring,
      3 => RouteNames.profileSettings,
      _ => RouteNames.adminDashboard,
    };
    if (currentRoute == target) return;
    if (currentRoute == RouteNames.adminDashboard) {
      Get.toNamed(target);
    } else {
      Get.offNamed(target);
    }
  }

  int _clientIndex(String route) {
    if (route == RouteNames.clientDashboard) {
      if (Get.isRegistered<ClientDashboardController>()) {
        return Get.find<ClientDashboardController>().selectedTab.value == 1 ? 1 : 0;
      }
      return 0;
    }
    if (route == RouteNames.createProject) return 2;
    if (route == RouteNames.projectChat) return 3;
    if (route == RouteNames.profileSettings) return 4;
    return 1;
  }

  void _onClientTap(int index, String currentRoute) {
    if (index == 0 || index == 1) {
      if (currentRoute == RouteNames.clientDashboard && Get.isRegistered<ClientDashboardController>()) {
        final ctrl = Get.find<ClientDashboardController>();
        ctrl.selectedTab.value = index;
        ctrl.loadDashboard();
      } else {
        Get.offAllNamed(RouteNames.clientDashboard);
        Future.microtask(() {
          if (Get.isRegistered<ClientDashboardController>()) {
            final ctrl = Get.find<ClientDashboardController>();
            ctrl.selectedTab.value = index;
            ctrl.loadDashboard();
          }
        });
      }
      return;
    }
    final target = switch (index) {
      2 => RouteNames.createProject,
      3 => RouteNames.projectChat,
      4 => RouteNames.profileSettings,
      _ => RouteNames.clientDashboard,
    };
    if (currentRoute == target) return;
    if (currentRoute == RouteNames.clientDashboard) {
      Get.toNamed(target);
    } else {
      Get.offNamed(target);
    }
  }
}
