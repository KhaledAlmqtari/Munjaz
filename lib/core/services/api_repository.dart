import 'dart:developer' as dev;
import '../network/api_client.dart';
import '../network/api_endpoints.dart';

class ApiRepository {
  final ApiClient _client = ApiClient();

  // --- Auth ---
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _client.post(ApiEndpoints.login, data: {'email': email, 'password': password});
    return res.data;
  }

  Future<Map<String, dynamic>> register(String name, String email, String password, String role, String? phone) async {
    final res = await _client.post(ApiEndpoints.register, data: {
      'full_name': name,
      'email': email,
      'password': password,
      'role': role,
      'phone': phone
    });
    return res.data;
  }

  Future<Map<String, dynamic>> getMe() async {
    final res = await _client.get(ApiEndpoints.me);
    return res.data['data'] ?? {};
  }

  Future<Map<String, dynamic>> updateProfile(String fullName, String? phone) async {
    final res = await _client.put(ApiEndpoints.updateProfile, data: {
      'full_name': fullName,
      'phone': phone,
    });
    return res.data;
  }

  Future<Map<String, dynamic>> changePassword(String currentPassword, String newPassword) async {
    final res = await _client.put(ApiEndpoints.updatePassword, data: {
      'current_password': currentPassword,
      'new_password': newPassword,
    });
    return res.data;
  }

  /// إرسال رمز OTP إلى البريد الإلكتروني
  Future<Map<String, dynamic>> sendOtp(String email) async {
    final res = await _client.post(ApiEndpoints.sendOtp, data: {'email': email});
    return res.data;
  }

  /// التحقق من صحة رمز OTP
  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    final res = await _client.post(ApiEndpoints.verifyOtp, data: {'email': email, 'otp': otp});
    return res.data;
  }

  /// إعادة ضبط كلمة المرور بعد التحقق من OTP
  Future<Map<String, dynamic>> resetPasswordWithOtp(String email, String otp, String newPassword) async {
    final res = await _client.post(ApiEndpoints.resetPasswordOtp, data: {
      'email': email,
      'otp': otp,
      'new_password': newPassword,
    });
    return res.data;
  }

  // --- Client Dashboard ---
  Future<Map<String, dynamic>> getClientDashboard() async {
    try {
      final res = await _client.get(ApiEndpoints.clientDashboard);
      return res.data;
    } catch (e) {
      dev.log('Client dashboard fetch error: $e');
      rethrow;
    }
  }

  // --- Projects ---
  Future<Map<String, dynamic>> createProject(Map<String, dynamic> data) async {
    final res = await _client.post(ApiEndpoints.projects, data: data);
    return res.data;
  }

  Future<List<dynamic>> getProjects() async {
    final res = await _client.get(ApiEndpoints.projects);
    return res.data['data'] ?? [];
  }

  Future<Map<String, dynamic>> getProjectDetails(String id) async {
    final res = await _client.get(ApiEndpoints.projectDetails(id));
    return res.data['data'] ?? {};
  }

  // --- Clarifications & AI Agent Pipeline ---
  Future<List<dynamic>> getClarification(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectClarification(projectId));
    return res.data['data'] ?? [];
  }

  Future<void> submitAnswers(String projectId, Map<String, String> answers) async {
    await _client.post(ApiEndpoints.submitAnswers(projectId), data: {'answers': answers});
  }

  Future<Map<String, dynamic>> getAgentWorkspace(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectAgents(projectId));
    return res.data['data'] ?? {};
  }

  Future<List<dynamic>> getRequirements(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectRequirements(projectId));
    return res.data['data'] ?? [];
  }

  Future<void> approveProject(String projectId) async {
    await _client.post(ApiEndpoints.projectApprove(projectId));
  }

  Future<Map<String, dynamic>> getProjectPlan(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectPlan(projectId));
    return res.data['data'] ?? {};
  }

  Future<Map<String, dynamic>> getEstimate(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectEstimate(projectId));
    return res.data['data'] ?? {};
  }

  Future<List<dynamic>> getMatches(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectMatches(projectId));
    return res.data['data'] ?? [];
  }

  Future<void> inviteFreelancer(String projectId, String freelancerId, String? msg) async {
    await _client.post(ApiEndpoints.projectInvite(projectId), data: {
      'freelancer_id': freelancerId,
      'message': msg
    });
  }

  // --- Deliverables & Quality ---
  Future<List<dynamic>> getDeliverables(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectDeliverables(projectId));
    return res.data['data'] ?? [];
  }

  Future<void> reviewDeliverable(String deliverableId, String status, String? notes) async {
    await _client.post(ApiEndpoints.reviewDeliverable(deliverableId), data: {'status': status, 'notes': notes});
  }

  Future<Map<String, dynamic>> getQuality(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectQuality(projectId));
    return res.data['data'] ?? {};
  }

  Future<Map<String, dynamic>> getFinalReport(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectReport(projectId));
    return res.data['data'] ?? {};
  }

  // --- Freelancer ---
  Future<Map<String, dynamic>> getFreelancerDashboard() async {
    final res = await _client.get(ApiEndpoints.freelancerDashboard);
    return res.data;
  }

  Future<Map<String, dynamic>> getFreelancerProfile() async {
    final res = await _client.get(ApiEndpoints.freelancerProfile);
    return res.data['data'] ?? {};
  }

  Future<void> updateFreelancerProfile(Map<String, dynamic> data) async {
    await _client.put(ApiEndpoints.freelancerProfile, data: data);
  }

  Future<List<dynamic>> getOpportunities() async {
    final res = await _client.get(ApiEndpoints.opportunities);
    return res.data['data'] ?? [];
  }

  Future<void> respondOpportunity(String id, String status) async {
    await _client.post(ApiEndpoints.respondOpportunity(id), data: {'status': status});
  }

  Future<List<dynamic>> getFreelancerTasks() async {
    final res = await _client.get(ApiEndpoints.freelancerTasks);
    return res.data['data'] ?? [];
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    await _client.put(ApiEndpoints.updateTaskStatus(taskId), data: {'status': status});
  }

  Future<void> submitDeliverable(String taskId, String fileName, String? notes) async {
    await _client.post(ApiEndpoints.submitTaskDeliverable(taskId), data: {
      'task_id': taskId,
      'file_name': fileName,
      'notes': notes
    });
  }

  Future<Map<String, dynamic>> getFreelancerPerformance() async {
    final res = await _client.get(ApiEndpoints.freelancerPerformance);
    return res.data['data'] ?? {};
  }

  // --- Admin ---
  Future<Map<String, dynamic>> getAdminDashboard() async {
    final res = await _client.get(ApiEndpoints.adminDashboard);
    return res.data['data'] ?? {};
  }

  Future<List<dynamic>> getAdminUsers() async {
    final res = await _client.get(ApiEndpoints.adminUsers);
    return res.data['data'] ?? [];
  }

  Future<void> toggleUserStatus(String userId) async {
    await _client.post(ApiEndpoints.toggleUserStatus(userId));
  }

  Future<List<dynamic>> getAdminProjects() async {
    final res = await _client.get(ApiEndpoints.adminProjects);
    return res.data['data'] ?? [];
  }

  Future<void> toggleProjectStatus(String projectId) async {
    await _client.post(ApiEndpoints.toggleProjectStatus(projectId));
  }

  Future<List<dynamic>> getAdminAgentRuns() async {
    final res = await _client.get(ApiEndpoints.adminAgentRuns);
    return res.data['data'] ?? [];
  }

  // --- Conversations & Shared Messages ---
  Future<List<dynamic>> getConversations() async {
    try {
      final res = await _client.get(ApiEndpoints.conversations);
      return res.data['data'] ?? [];
    } catch (_) {
      return [];
    }
  }

  Future<List<dynamic>> getProjectMessages(String projectId) async {
    final res = await _client.get(ApiEndpoints.projectMessages(projectId));
    return res.data['data'] ?? [];
  }

  Future<void> sendProjectMessage(String projectId, String text) async {
    await _client.post(ApiEndpoints.projectMessages(projectId), data: {'content': text});
  }

  // --- Real Notifications ---
  Future<List<dynamic>> getNotifications() async {
    final res = await _client.get(ApiEndpoints.notifications);
    return res.data['data'] ?? [];
  }

  Future<void> markNotificationRead(String id) async {
    await _client.post(ApiEndpoints.markNotificationRead(id));
  }

  Future<void> markAllNotificationsRead() async {
    await _client.post(ApiEndpoints.markAllNotificationsRead);
  }
}
