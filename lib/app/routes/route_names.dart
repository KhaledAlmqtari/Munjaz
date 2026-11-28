abstract class RouteNames {
  // Common / Auth (01 - 06)
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String accountType = '/account-type';
  static const String chooseAccountType = '/account-type';
  static const String login = '/login';
  static const String register = '/register';
  static const String passwordRecovery = '/password-recovery';

  // Client Journey (07 - 17)
  static const String clientDashboard = '/client/dashboard';
  static const String createProject = '/client/projects/create';
  static const String clientProjectCreate = '/client/projects/create';
  static const String clarificationQuestions = '/client/projects/clarification';
  static const String clientClarification = '/client/projects/clarification';
  static const String agentsWorkspace = '/client/projects/agents';
  static const String clientAgentWorkspace = '/client/projects/agents';
  static const String analysisReport = '/client/projects/report';
  static const String clientAnalysisReport = '/client/projects/report';
  static const String projectPlan = '/client/projects/plan';
  static const String clientProjectPlan = '/client/projects/plan';
  static const String estimation = '/client/projects/estimate';
  static const String clientEstimation = '/client/projects/estimate';
  static const String freelancerMatching = '/client/projects/matching';
  static const String clientMatching = '/client/projects/matching';
  static const String freelancerDetails = '/client/freelancers/details';
  static const String clientFreelancerDetails = '/client/freelancers/details';
  static const String projectWorkspace = '/client/projects/workspace';
  static const String clientProjectWorkspace = '/client/projects/workspace';
  static const String deliverablesReview = '/client/projects/deliverables';
  static const String clientDeliverablesReview = '/client/projects/deliverables';

  // Shared Chat (18)
  static const String projectChat = '/projects/chat';

  // Freelancer Journey (19 - 25)
  static const String freelancerDashboard = '/freelancer/dashboard';
  static const String freelancerProfileSetup = '/freelancer/profile/setup';
  static const String opportunities = '/freelancer/opportunities';
  static const String freelancerOpportunities = '/freelancer/opportunities';
  static const String opportunityDetails = '/freelancer/opportunities/details';
  static const String freelancerOpportunityDetails = '/freelancer/opportunities/details';
  static const String taskBoard = '/freelancer/tasks';
  static const String freelancerTasksBoard = '/freelancer/tasks';
  static const String taskDetails = '/freelancer/tasks/details';
  static const String freelancerTaskDetails = '/freelancer/tasks/details';
  static const String freelancerPerformance = '/freelancer/performance';

  // Admin Center (26 - 28)
  static const String adminDashboard = '/admin/dashboard';
  static const String adminManagement = '/admin/management';
  static const String adminAgentMonitoring = '/admin/agents';

  // Common Shared (29 - 30)
  static const String notifications = '/notifications';
  static const String profileSettings = '/settings';
}

typedef AppRoutes = RouteNames;
