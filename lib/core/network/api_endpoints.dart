import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

abstract final class ApiEndpoints {
  /// الـ IP يتغير تلقائياً:
  /// - المحاكي (Emulator): 10.0.2.2 يوجّه لـ localhost الكمبيوتر
  /// - جهاز حقيقي USB/Wi-Fi: IP الكمبيوتر على الشبكة المحلية
  static String? activeBaseUrl;

  static List<String> get candidateBaseUrls {
    const customUrl = String.fromEnvironment('API_BASE_URL', defaultValue: '');
    if (customUrl.isNotEmpty) return [customUrl];
    if (!kIsWeb) {
      try {
        if (Platform.isAndroid) {
          return const [
            'http://localhost:8000/api/v1',
            'http://192.168.8.151:8000/api/v1',
            'http://10.0.2.2:8000/api/v1',
          ];
        }
      } catch (_) {}
    }
    return const ['http://localhost:8000/api/v1'];
  }

  static String get baseUrl {
    if (activeBaseUrl != null) return activeBaseUrl!;
    return candidateBaseUrls.first;
  }

  // Auth
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String recoverPassword = '/auth/recover-password';
  static const String resetPassword = '/auth/reset-password';
  static const String sendOtp = '/auth/send-otp';          // إرسال رمز OTP للبريد
  static const String verifyOtp = '/auth/verify-otp';      // التحقق من رمز OTP
  static const String resetPasswordOtp = '/auth/reset-password-otp'; // إعادة ضبط بكلمة مرور جديدة
  static const String me = '/me';
  static const String updateProfile = '/me';
  static const String updatePassword = '/me/password';

  // Client
  static const String clientDashboard = '/client/dashboard';
  static const String projects = '/projects';
  static String projectDetails(String id) => '/projects/$id';
  static String projectClarification(String id) => '/projects/$id/clarification';
  static String submitAnswers(String id) => '/projects/$id/clarification/answers';
  static String projectAgents(String id) => '/projects/$id/agents';
  static String projectRequirements(String id) => '/projects/$id/requirements';
  static String projectApprove(String id) => '/projects/$id/approve';
  static String projectPlan(String id) => '/projects/$id/plan';
  static String projectEstimate(String id) => '/projects/$id/estimate';
  static String projectMatches(String id) => '/projects/$id/matches';
  static String projectInvite(String id) => '/projects/$id/invite';
  static String projectReport(String id) => '/projects/$id/report';
  static String projectQuality(String id) => '/projects/$id/quality';
  static String projectDeliverables(String id) => '/projects/$id/deliverables';
  static String reviewDeliverable(String id) => '/deliverables/$id/review';

  // Freelancer
  static const String freelancerDashboard = '/freelancer/dashboard';
  static const String freelancerProfile = '/freelancer/profile';
  static const String opportunities = '/freelancer/opportunities';
  static String respondOpportunity(String id) => '/opportunities/$id/respond';
  static const String freelancerTasks = '/freelancer/tasks';
  static String updateTaskStatus(String id) => '/tasks/$id/status';
  static String submitTaskDeliverable(String id) => '/tasks/$id/deliverables';
  static const String freelancerPerformance = '/freelancer/performance';

  // Admin
  static const String adminDashboard = '/admin/dashboard';
  static const String adminUsers = '/admin/users';
  static String toggleUserStatus(String id) => '/admin/users/$id/status';
  static const String adminProjects = '/admin/projects';
  static String toggleProjectStatus(String id) => '/admin/projects/$id/status';
  static const String adminAgentRuns = '/admin/agent-runs';

  // Shared
  static String projectMessages(String id) => '/projects/$id/messages';
  static const String conversations = '/conversations';
  static const String notifications = '/notifications';
  static String markNotificationRead(String id) => '/notifications/$id/read';
  static const String markAllNotificationsRead = '/notifications/read-all';
}
