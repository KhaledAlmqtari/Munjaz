import 'package:get/get.dart';
import 'route_names.dart';
import '../middleware/auth_middleware.dart';

// Authentication
import '../../features/authentication/presentation/bindings/auth_binding.dart';
import '../../features/authentication/presentation/pages/splash_page.dart';
import '../../features/authentication/presentation/pages/onboarding_page.dart';
import '../../features/authentication/presentation/pages/choose_account_type_page.dart';
import '../../features/authentication/presentation/pages/login_page.dart';
import '../../features/authentication/presentation/pages/register_page.dart';
import '../../features/authentication/presentation/pages/password_recovery_page.dart';

// Client Journey (07 - 18)
import '../../features/client_dashboard/presentation/controllers/client_dashboard_controller.dart';
import '../../features/client_dashboard/presentation/pages/client_dashboard_page.dart';
import '../../features/projects/presentation/controllers/projects_controller.dart';
import '../../features/projects/presentation/pages/create_project_page.dart';
import '../../features/clarification/presentation/controllers/clarification_controller.dart';
import '../../features/clarification/presentation/pages/clarification_page.dart';
import '../../features/agent_workspace/presentation/controllers/agent_workspace_controller.dart';
import '../../features/agent_workspace/presentation/pages/agent_workspace_page.dart';
import '../../features/analysis_report/presentation/controllers/analysis_report_controller.dart';
import '../../features/analysis_report/presentation/pages/analysis_report_page.dart';
import '../../features/planning/presentation/controllers/planning_controller.dart';
import '../../features/planning/presentation/pages/project_plan_page.dart';
import '../../features/estimation/presentation/controllers/estimation_controller.dart';
import '../../features/estimation/presentation/pages/estimation_page.dart';
import '../../features/matching/presentation/controllers/matching_controller.dart';
import '../../features/matching/presentation/pages/freelancer_matching_page.dart';
import '../../features/freelancer_details/presentation/controllers/freelancer_details_controller.dart';
import '../../features/freelancer_details/presentation/pages/freelancer_details_page.dart';
import '../../features/project_workspace/presentation/controllers/project_workspace_controller.dart';
import '../../features/project_workspace/presentation/pages/project_workspace_page.dart';
import '../../features/deliverables/presentation/controllers/deliverables_controller.dart';
import '../../features/deliverables/presentation/pages/deliverables_review_page.dart';
import '../../features/project_chat/presentation/bindings/project_chat_binding.dart';
import '../../features/project_chat/presentation/pages/project_chat_page.dart';

// Freelancer Journey (19 - 25)
import '../../features/freelancer_dashboard/presentation/controllers/freelancer_dashboard_controller.dart';
import '../../features/freelancer_dashboard/presentation/pages/freelancer_dashboard_page.dart';
import '../../features/freelancer_profile/presentation/pages/freelancer_profile_setup_page.dart';
import '../../features/opportunities/presentation/controllers/opportunities_controller.dart';
import '../../features/opportunities/presentation/pages/opportunities_page.dart';
import '../../features/opportunities/presentation/pages/opportunity_details_page.dart';
import '../../features/tasks/presentation/controllers/tasks_controller.dart';
import '../../features/tasks/presentation/pages/task_board_page.dart';
import '../../features/tasks/presentation/pages/task_details_page.dart';
import '../../features/freelancer_performance/presentation/pages/freelancer_performance_page.dart';

// Admin Journey (26 - 28)
import '../../features/admin/presentation/controllers/admin_dashboard_controller.dart';
import '../../features/admin/presentation/pages/admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/management_center_page.dart';
import '../../features/admin/presentation/pages/agent_monitoring_page.dart';

// Shared Common (29 - 30)
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/profile_settings/presentation/pages/profile_settings_page.dart';

/// AppPages - تعريف جميع مسارات التطبيق
///
/// الصفحات العامة (Splash, Onboarding, AccountType, Login, Register, PasswordRecovery)
/// لا تخضع لـ AuthMiddleware.
///
/// جميع الصفحات الداخلية (Dashboard, Projects, ...) تستخدم [AuthMiddleware]
/// الذي يعيد توجيه المستخدم غير المسجّل إلى صفحة Login تلقائياً.
class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = <GetPage>[
    // 01. Splash - لا حماية (شاشة بداية)
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      binding: AuthBinding(),
    ),
    // 02. Onboarding - لا حماية
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      binding: AuthBinding(),
    ),
    // 03. Choose Account Type - لا حماية
    GetPage(
      name: AppRoutes.chooseAccountType,
      page: () => const ChooseAccountTypePage(),
      binding: AuthBinding(),
    ),
    // 04. Login - لا حماية (لكن يُعاد توجيه المستخدم المسجّل للـ Dashboard)
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 05. Register - لا حماية (لكن يُعاد توجيه المستخدم المسجّل للـ Dashboard)
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 06. Password Recovery - لا حماية
    GetPage(
      name: AppRoutes.passwordRecovery,
      page: () => const PasswordRecoveryPage(),
      binding: AuthBinding(),
    ),

    // 07. Client Dashboard - محمي بالمصادقة
    GetPage(
      name: AppRoutes.clientDashboard,
      page: () => const ClientDashboardPage(),
      binding: ClientDashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 08. Create Project - محمي
    GetPage(
      name: AppRoutes.createProject,
      page: () => const CreateProjectPage(),
      binding: ProjectsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 09. Clarification Questions - محمي
    GetPage(
      name: AppRoutes.clarificationQuestions,
      page: () => const ClarificationPage(),
      binding: ClarificationBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 10. AI Agents Workspace - محمي
    GetPage(
      name: AppRoutes.agentsWorkspace,
      page: () => const AgentsWorkspacePage(),
      binding: AgentWorkspaceBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 11. Analysis Report - محمي
    GetPage(
      name: AppRoutes.analysisReport,
      page: () => const AnalysisReportPage(),
      binding: AnalysisReportBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 12. Project Plan (WBS) - محمي
    GetPage(
      name: AppRoutes.projectPlan,
      page: () => const ProjectPlanPage(),
      binding: PlanningBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 13. Estimation - محمي
    GetPage(
      name: AppRoutes.estimation,
      page: () => const EstimationPage(),
      binding: EstimationBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 14. Freelancer Matching - محمي
    GetPage(
      name: AppRoutes.freelancerMatching,
      page: () => const FreelancerMatchingPage(),
      binding: MatchingBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 15. Freelancer Details - محمي
    GetPage(
      name: AppRoutes.freelancerDetails,
      page: () => const FreelancerDetailsPage(),
      binding: FreelancerDetailsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 16. Project Workspace - محمي
    GetPage(
      name: AppRoutes.projectWorkspace,
      page: () => const ProjectWorkspacePage(),
      binding: ProjectWorkspaceBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 17. Deliverables Review - محمي
    GetPage(
      name: AppRoutes.deliverablesReview,
      page: () => const DeliverablesReviewPage(),
      binding: DeliverableReviewBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 18. Project Chat - محمي
    GetPage(
      name: AppRoutes.projectChat,
      page: () => ProjectChatPage(),
      binding: ProjectChatBinding(),
      middlewares: [AuthMiddleware()],
    ),

    // 19. Freelancer Dashboard - محمي
    GetPage(
      name: AppRoutes.freelancerDashboard,
      page: () => const FreelancerDashboardPage(),
      binding: FreelancerDashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 20. Freelancer Profile Setup - محمي
    GetPage(
      name: AppRoutes.freelancerProfileSetup,
      page: () => const FreelancerProfileSetupPage(),
      binding: FreelancerProfileSetupBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 21. Opportunities - محمي
    GetPage(
      name: AppRoutes.opportunities,
      page: () => const OpportunitiesPage(),
      binding: OpportunitiesBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 22. Opportunity Details - محمي
    GetPage(
      name: AppRoutes.opportunityDetails,
      page: () => const OpportunityDetailsPage(),
      binding: OpportunitiesBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 23. Task Board (Kanban) - محمي
    GetPage(
      name: AppRoutes.taskBoard,
      page: () => const TaskBoardPage(),
      binding: TasksBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 24. Task Details & Submission - محمي
    GetPage(
      name: AppRoutes.taskDetails,
      page: () => TaskDetailsPage(),
      binding: TasksBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 25. Freelancer Performance - محمي
    GetPage(
      name: AppRoutes.freelancerPerformance,
      page: () => const FreelancerPerformancePage(),
      binding: FreelancerPerformanceBinding(),
      middlewares: [AuthMiddleware()],
    ),

    // 26. Admin Dashboard - محمي
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardPage(),
      binding: AdminDashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 27. Management Center - محمي
    GetPage(
      name: AppRoutes.adminManagement,
      page: () => const ManagementCenterPage(),
      binding: ManagementCenterBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 28. Agent Monitoring - محمي
    GetPage(
      name: AppRoutes.adminAgentMonitoring,
      page: () => const AgentMonitoringPage(),
      binding: AgentMonitoringBinding(),
      middlewares: [AuthMiddleware()],
    ),

    // 29. Notifications - محمي
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsPage(),
      binding: NotificationsBinding(),
      middlewares: [AuthMiddleware()],
    ),
    // 30. Profile & Settings - محمي
    GetPage(
      name: AppRoutes.profileSettings,
      page: () => const ProfileSettingsPage(),
      binding: ProfileSettingsBinding(),
      middlewares: [AuthMiddleware()],
    ),
  ];
}
