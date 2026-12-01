import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:munjiz_app/app/app.dart';
import 'package:munjiz_app/app/middleware/auth_middleware.dart';
import 'package:munjiz_app/app/routes/app_pages.dart';
import 'package:munjiz_app/app/routes/route_names.dart';
import 'package:munjiz_app/core/localization/app_translations.dart';
import 'package:munjiz_app/core/localization/locale_controller.dart';
import 'package:munjiz_app/core/storage/local_preferences.dart';
import 'package:munjiz_app/core/theme/theme_controller.dart';
import 'package:munjiz_app/core/theme/app_theme.dart';
import 'package:munjiz_app/core/theme/tokens/app_colors.dart';

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await LocalPreferences.init();
    Get.reset();
    Get.put(ThemeController());
    Get.put(LocaleController());
  });

  test('iOS design colors match MUNJIZ specification', () {
    expect(AppColors.lightBackground, const Color(0xFFF2F2F7));
    expect(AppColors.lightCard, const Color(0xFFFFFFFF));
    expect(AppColors.lightTextPrimary, const Color(0xFF000000));
    expect(AppColors.lightBorder, const Color(0xFFC6C6C8));
    expect(AppColors.lightCopper, const Color(0xFFB86F45));

    expect(AppColors.darkBackground, const Color(0xFF000000));
    expect(AppColors.darkCard, const Color(0xFF1C1C1E));
    expect(AppColors.darkTextPrimary, const Color(0xFFFFFFFF));
    expect(AppColors.darkBorder, const Color(0xFF38383A));
    expect(AppColors.darkCopper, const Color(0xFFE39A6B));
  });

  test('All 30 screen routes are registered in AppPages', () {
    final routeNames = AppPages.routes.map((r) => r.name).toSet();
    final expected30 = [
      RouteNames.splash,
      RouteNames.onboarding,
      RouteNames.chooseAccountType,
      RouteNames.login,
      RouteNames.register,
      RouteNames.passwordRecovery,
      RouteNames.clientDashboard,
      RouteNames.createProject,
      RouteNames.clarificationQuestions,
      RouteNames.agentsWorkspace,
      RouteNames.analysisReport,
      RouteNames.projectPlan,
      RouteNames.estimation,
      RouteNames.freelancerMatching,
      RouteNames.freelancerDetails,
      RouteNames.projectWorkspace,
      RouteNames.deliverablesReview,
      RouteNames.projectChat,
      RouteNames.freelancerDashboard,
      RouteNames.freelancerProfileSetup,
      RouteNames.opportunities,
      RouteNames.opportunityDetails,
      RouteNames.taskBoard,
      RouteNames.taskDetails,
      RouteNames.freelancerPerformance,
      RouteNames.adminDashboard,
      RouteNames.adminManagement,
      RouteNames.adminAgentMonitoring,
      RouteNames.notifications,
      RouteNames.profileSettings,
    ];
    for (final route in expected30) {
      expect(routeNames.contains(route), isTrue, reason: 'Missing route: $route');
    }
    expect(expected30.length, 30);
  });

  test('AuthMiddleware enforces authentication and role-based access', () async {
    final mw = AuthMiddleware();

    // Unauthenticated user redirected to login for protected route
    expect(mw.redirect(RouteNames.clientDashboard)?.name, RouteNames.login);

    // Client user blocked from admin and freelancer routes
    await LocalPreferences.saveAuth(
      token: 'user_123',
      userId: '123',
      name: 'Client User',
      email: 'c@test.com',
      role: 'client',
    );
    expect(mw.redirect(RouteNames.adminDashboard)?.name, RouteNames.clientDashboard);
    expect(mw.redirect(RouteNames.freelancerDashboard)?.name, RouteNames.clientDashboard);
    expect(mw.redirect(RouteNames.clientDashboard), isNull);

    // Freelancer user blocked from client and admin routes
    await LocalPreferences.saveAuth(
      token: 'user_456',
      userId: '456',
      name: 'Freelancer User',
      email: 'f@test.com',
      role: 'freelancer',
    );
    expect(mw.redirect(RouteNames.adminDashboard)?.name, RouteNames.freelancerDashboard);
    expect(mw.redirect(RouteNames.clientDashboard)?.name, RouteNames.freelancerDashboard);
    expect(mw.redirect(RouteNames.freelancerDashboard), isNull);
  });

  testWidgets('ThemeController and LocaleController toggle properly with MunjizApp', (WidgetTester tester) async {
    await tester.pumpWidget(const MunjizApp());
    await tester.pump(const Duration(milliseconds: 50));

    final themeCtrl = Get.find<ThemeController>();
    final localeCtrl = Get.find<LocaleController>();

    expect(themeCtrl.isDarkMode.value, isFalse);
    themeCtrl.toggleTheme();
    await tester.pump();
    expect(themeCtrl.isDarkMode.value, isTrue);

    expect(localeCtrl.isArabic.value, isTrue);
    expect(localeCtrl.currentLocale.languageCode, 'ar');
    localeCtrl.toggleLocale();
    await tester.pump();
    expect(localeCtrl.isArabic.value, isFalse);
    expect(localeCtrl.currentLocale.languageCode, 'en');

    // Drain splash timer (800ms) so no pending timer remains
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('FreelancerDashboardPage and OpportunitiesPage render without errors', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await LocalPreferences.saveAuth(
      token: 'local_session_freelancer',
      userId: 'u_fl_1',
      name: 'مستقل اختبار',
      email: 'fl@test.com',
      role: 'freelancer',
    );
    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('ar', 'SA'),
        fallbackLocale: const Locale('ar', 'SA'),
        initialRoute: RouteNames.freelancerDashboard,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('بوابة المستقل'), findsOneWidget);
    expect(find.text('فرص المشاريع'), findsOneWidget);

    Get.toNamed(RouteNames.opportunities);
    await tester.pumpAndSettle();
    expect(find.text('فرص المشاريع المتاحة'), findsOneWidget);
    expect(find.text('التفاصيل والتقديم'), findsWidgets);
  });

  testWidgets('All Client pages render without RenderFlex overflow at 360x780', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 780));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await LocalPreferences.saveAuth(
      token: 'local_session_client',
      userId: 'u_cl_1',
      name: 'عميل اختبار',
      email: 'cl@test.com',
      role: 'client',
    );

    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.lightTheme,
        translations: AppTranslations(),
        locale: const Locale('ar', 'SA'),
        fallbackLocale: const Locale('ar', 'SA'),
        initialRoute: RouteNames.clientDashboard,
        getPages: AppPages.routes,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('لوحة تحكم العميل'), findsOneWidget);

    final clientRoutes = [
      RouteNames.createProject,
      RouteNames.clarificationQuestions,
      RouteNames.analysisReport,
      RouteNames.projectPlan,
      RouteNames.estimation,
      RouteNames.freelancerMatching,
      RouteNames.freelancerDetails,
      RouteNames.projectWorkspace,
      RouteNames.deliverablesReview,
      RouteNames.projectChat,
    ];

    for (final route in clientRoutes) {
      Get.toNamed(route, arguments: {'projectId': 'proj-1', 'projectTitle': 'مشروع تجريبي'});
      await tester.pumpAndSettle();
    }
  });
}
