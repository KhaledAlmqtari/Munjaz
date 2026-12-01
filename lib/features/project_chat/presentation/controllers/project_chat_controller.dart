import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String message;
  final DateTime timestamp;
  final bool isFromMe;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    required this.message,
    required this.timestamp,
    required this.isFromMe,
  });
}

class ProjectChatController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final messages = <ChatMessageModel>[].obs;
  final conversations = <Map<String, dynamic>>[].obs;
  final isLoading = true.obs;
  final isSending = false.obs;

  late String projectId;
  late String projectTitle;
  late String currentUserId;
  late String currentUserName;
  late String currentUserRole;

  final ScrollController scrollController = ScrollController();
  Timer? _syncTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    projectId = args['projectId']?.toString() ?? '';
    projectTitle = args['projectTitle']?.toString() ?? 'محادثة المشروع';
    currentUserId = LocalPreferences.userId ?? '';
    currentUserName = LocalPreferences.userName ?? 'أنا';
    currentUserRole = (LocalPreferences.userRole ?? 'CLIENT').toUpperCase();

    _initChat();

    // Real-time synchronization every 2.5 seconds
    _syncTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (projectId.isNotEmpty) {
        syncNewMessages();
      }
      loadConversations();
    });
  }

  Future<void> _initChat() async {
    await loadConversations();
    if (projectId.isEmpty && conversations.isNotEmpty) {
      projectId = conversations.first['project_id']?.toString() ?? '';
      projectTitle = conversations.first['project_title']?.toString() ?? 'محادثة المشروع';
    }
    if (projectId.isNotEmpty) {
      await loadMessages();
    } else {
      isLoading.value = false;
    }
  }

  Future<void> loadConversations() async {
    try {
      final list = await _api.getConversations();
      conversations.value = list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {}
  }

  Future<void> loadMessages() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    isLoading.value = true;
    try {
      final res = await _api.getProjectMessages(projectId);
      _updateMessagesList(res);
    } catch (_) {
      // Network error handled cleanly
    } finally {
      isLoading.value = false;
      _scrollToBottom();
    }
  }

  Future<void> syncNewMessages() async {
    try {
      final res = await _api.getProjectMessages(projectId);
      if (res.length != messages.length) {
        _updateMessagesList(res);
        _scrollToBottom();
      }
    } catch (_) {}
  }

  void _updateMessagesList(List<dynamic> res) {
    messages.value = res.map((item) {
      final m = item as Map<String, dynamic>;
      final sId = m['sender_id']?.toString() ?? '';
      final isMe = (m['is_me'] == true) || (sId.isNotEmpty && sId == currentUserId);
      return ChatMessageModel(
        id: m['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: sId,
        senderName: m['sender_name'] ?? (isMe ? currentUserName : 'الطرف الآخر'),
        senderRole: m['sender_role'] ?? (isMe ? currentUserRole : 'CLIENT'),
        message: m['message'] ?? m['content'] ?? '',
        timestamp: DateTime.tryParse(m['created_at'] ?? '') ?? DateTime.now(),
        isFromMe: isMe,
      );
    }).toList();
  }

  Future<void> sendMessage(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    isSending.value = true;

    // Optimistically add to list
    final tempMsg = ChatMessageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderId: currentUserId,
      senderName: currentUserName,
      senderRole: currentUserRole,
      message: cleanText,
      timestamp: DateTime.now(),
      isFromMe: true,
    );
    messages.add(tempMsg);
    _scrollToBottom();

    try {
      // Persistent save in PostgreSQL backend
      await _api.sendProjectMessage(projectId, cleanText);
      // Synchronize with server to get exact ID and state
      await syncNewMessages();
    } catch (_) {
      messages.removeWhere((m) => m.id == tempMsg.id);
      Get.snackbar('فشل الإرسال', 'تعذر إرسال الرسالة، يرجى التحقق من الاتصال والمحاولة مجدداً', snackPosition: SnackPosition.BOTTOM);
    } finally {
      isSending.value = false;
    }
  }

  void switchConversation(String newProjectId, String newTitle) {
    if (projectId == newProjectId) return;
    projectId = newProjectId;
    projectTitle = newTitle;
    messages.clear();
    loadMessages();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  void onClose() {
    _syncTimer?.cancel();
    scrollController.dispose();
    super.onClose();
  }
}
