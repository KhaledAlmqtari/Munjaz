import 'package:get/get.dart';
import 'route_names.dart';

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

class AppPages {
  static const initial = AppRoutes.splash;

  static final routes = <GetPage>[
    // 01. Splash
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashPage(),
      binding: AuthBinding(),
    ),
    // 02. Onboarding
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingPage(),
      binding: AuthBinding(),
    ),
    // 03. Choose Account Type
    GetPage(
      name: AppRoutes.chooseAccountType,
      page: () => const ChooseAccountTypePage(),
      binding: AuthBinding(),
    ),
    // 04. Login
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: AuthBinding(),
    ),
    // 05. Register
    GetPage(
      name: AppRoutes.register,
      page: () => const RegisterPage(),
      binding: AuthBinding(),
    ),
    // 06. Password Recovery
    GetPage(
      name: AppRoutes.passwordRecovery,
      page: () => const PasswordRecoveryPage(),
      binding: AuthBinding(),
    ),

    // 07. Client Dashboard
    GetPage(
      name: AppRoutes.clientDashboard,
      page: () => const ClientDashboardPage(),
      binding: ClientDashboardBinding(),
    ),
    // 08. Create Project
    GetPage(
      name: AppRoutes.createProject,
      page: () => const CreateProjectPage(),
      binding: ProjectsBinding(),
    ),
    // 09. Clarification Questions
    GetPage(
      name: AppRoutes.clarificationQuestions,
      page: () => const ClarificationPage(),
      binding: ClarificationBinding(),
    ),
    // 10. AI Agents Workspace
    GetPage(
      name: AppRoutes.agentsWorkspace,
      page: () => const AgentsWorkspacePage(),
      binding: AgentWorkspaceBinding(),
    ),
    // 11. Analysis Report
    GetPage(
      name: AppRoutes.analysisReport,
      page: () => const AnalysisReportPage(),
      binding: AnalysisReportBinding(),
    ),
    // 12. Project Plan (WBS)
    GetPage(
      name: AppRoutes.projectPlan,
      page: () => const ProjectPlanPage(),
      binding: PlanningBinding(),
    ),
    // 13. Estimation
    GetPage(
      name: AppRoutes.estimation,
      page: () => const EstimationPage(),
      binding: EstimationBinding(),
    ),
    // 14. Freelancer Matching
    GetPage(
      name: AppRoutes.freelancerMatching,
      page: () => const FreelancerMatchingPage(),
      binding: MatchingBinding(),
    ),
    // 15. Freelancer Details
    GetPage(
      name: AppRoutes.freelancerDetails,
      page: () => const FreelancerDetailsPage(),
      binding: FreelancerDetailsBinding(),
    ),
    // 16. Project Workspace
    GetPage(
      name: AppRoutes.projectWorkspace,
      page: () => const ProjectWorkspacePage(),
      binding: ProjectWorkspaceBinding(),
    ),
    // 17. Deliverables Review
    GetPage(
      name: AppRoutes.deliverablesReview,
      page: () => const DeliverablesReviewPage(),
      binding: DeliverableReviewBinding(),
    ),
    // 18. Project Chat
    GetPage(
      name: AppRoutes.projectChat,
      page: () => ProjectChatPage(),
      binding: ProjectChatBinding(),
    ),

    // 19. Freelancer Dashboard
    GetPage(
      name: AppRoutes.freelancerDashboard,
      page: () => const FreelancerDashboardPage(),
      binding: FreelancerDashboardBinding(),
    ),
    // 20. Freelancer Profile Setup
    GetPage(
      name: AppRoutes.freelancerProfileSetup,
      page: () => const FreelancerProfileSetupPage(),
      binding: FreelancerProfileSetupBinding(),
    ),
    // 21. Opportunities
    GetPage(
      name: AppRoutes.opportunities,
      page: () => const OpportunitiesPage(),
      binding: OpportunitiesBinding(),
    ),
    // 22. Opportunity Details
    GetPage(
      name: AppRoutes.opportunityDetails,
      page: () => const OpportunityDetailsPage(),
      binding: OpportunitiesBinding(),
    ),
    // 23. Task Board (Kanban)
    GetPage(
      name: AppRoutes.taskBoard,
      page: () => const TaskBoardPage(),
      binding: TasksBinding(),
    ),
    // 24. Task Details & Submission
    GetPage(
      name: AppRoutes.taskDetails,
      page: () => TaskDetailsPage(),
      binding: TasksBinding(),
    ),
    // 25. Freelancer Performance
    GetPage(
      name: AppRoutes.freelancerPerformance,
      page: () => const FreelancerPerformancePage(),
      binding: FreelancerPerformanceBinding(),
    ),

    // 26. Admin Dashboard
    GetPage(
      name: AppRoutes.adminDashboard,
      page: () => const AdminDashboardPage(),
      binding: AdminDashboardBinding(),
    ),
    // 27. Management Center
    GetPage(
      name: AppRoutes.adminManagement,
      page: () => const ManagementCenterPage(),
      binding: ManagementCenterBinding(),
    ),
    // 28. Agent Monitoring
    GetPage(
      name: AppRoutes.adminAgentMonitoring,
      page: () => const AgentMonitoringPage(),
      binding: AgentMonitoringBinding(),
    ),

    // 29. Notifications
    GetPage(
      name: AppRoutes.notifications,
      page: () => const NotificationsPage(),
      binding: NotificationsBinding(),
    ),
    // 30. Profile & Settings
    GetPage(
      name: AppRoutes.profileSettings,
      page: () => const ProfileSettingsPage(),
      binding: ProfileSettingsBinding(),
    ),
  ];
}
