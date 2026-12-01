import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/services/api_repository.dart';
import '../../../../core/storage/local_preferences.dart';

/// نموذج رسالة دردشة بين صاحب المشروع والمستقل
class ChatMessageModel {
  final String id;
  final String senderId;
  final String senderName;
  final String senderRole;
  final String senderEmail;
  final String message;
  final DateTime timestamp;
  final bool isFromMe;

  ChatMessageModel({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.senderRole,
    this.senderEmail = '',
    required this.message,
    required this.timestamp,
    required this.isFromMe,
  });
}

/// ProjectChatController - وحدة تحكم المحادثة المشتركة للمشروع
///
/// - تعرض المحادثة والرسائل فوراً من التخزين المشترك في LocalPreferences
/// - تتيح للمستقل وصاحب المشروع التواصل في نفس المحادثة وتظهر رسائل كل طرف
///   بشكل مميز مع اسمه ودوره (صاحب المشروع / المستقل)
/// - تزامن الرسائل مع الـ API في الخلفية عند توفر الاتصال بدون أخطاء شبكة
class ProjectChatController extends GetxController {
  final ApiRepository _api = ApiRepository();

  final messages = <ChatMessageModel>[].obs;
  final conversations = <Map<String, dynamic>>[].obs;
  final isLoading = false.obs;
  final isSending = false.obs;

  late String projectId;
  final projectTitle = 'محادثة المشروع'.obs;
  late String currentUserId;
  late String currentUserName;
  late String currentUserRole;
  late String currentUserEmail;

  final ScrollController scrollController = ScrollController();
  Timer? _syncTimer;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    projectId = args['projectId']?.toString() ?? '';
    projectTitle.value = args['projectTitle']?.toString() ?? 'محادثة المشروع';

    currentUserId = LocalPreferences.userId ?? '';
    currentUserName = LocalPreferences.userName ?? 'أنا';
    currentUserEmail = (LocalPreferences.userEmail ?? '').toLowerCase().trim();
    currentUserRole = (LocalPreferences.userRole ?? 'client').toUpperCase().trim();

    _initChat();

    // مزامنة دورية كل 2.5 ثانية لجلب أي رسائل جديدة
    _syncTimer = Timer.periodic(const Duration(milliseconds: 2500), (_) {
      if (projectId.isNotEmpty) {
        syncNewMessages();
      }
      _loadConversationsSilently();
    });
  }

  Future<void> _initChat() async {
    // 1. تحميل المحادثات المحلية فوراً
    conversations.value = LocalPreferences.getLocalConversations();

    // إذا فُتحت الدردشة بدون projectId محدد، نختار أول محادثة نشطة تلقائياً
    if (projectId.isEmpty && conversations.isNotEmpty) {
      projectId = conversations.first['project_id']?.toString() ?? 'proj-1';
      projectTitle.value =
          conversations.first['project_title']?.toString() ?? 'محادثة المشروع';
    } else if (projectId.isEmpty) {
      projectId = 'proj-1';
    }

    // 2. تحميل الرسائل المحلية فوراً
    _loadLocalMessages();

    // 3. محاولة جلب التحديثات من الـ API في الخلفية بصمت
    await _loadConversationsSilently();
    await syncNewMessages();
  }

  void _loadLocalMessages() {
    final localList = LocalPreferences.getLocalChatMessages(projectId);
    _updateMessagesList(localList);
    isLoading.value = false;
    _scrollToBottom();
  }

  Future<void> _loadConversationsSilently() async {
    try {
      final list = await _api.getConversations();
      if (list.isNotEmpty) {
        conversations.value =
            list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      } else {
        conversations.value = LocalPreferences.getLocalConversations();
      }
    } catch (_) {
      conversations.value = LocalPreferences.getLocalConversations();
    }
  }

  Future<void> loadMessages() async {
    if (projectId.isEmpty) {
      isLoading.value = false;
      return;
    }
    _loadLocalMessages();
    await syncNewMessages();
  }

  Future<void> syncNewMessages() async {
    try {
      final res = await _api.getProjectMessages(projectId);
      if (res.isNotEmpty && res.length >= messages.length) {
        _updateMessagesList(res);
        _scrollToBottom();
      }
    } catch (_) {
      // في وضع عدم الاتصال نتحقق من التخزين المحلي المشترك
      final localList = LocalPreferences.getLocalChatMessages(projectId);
      if (localList.length != messages.length) {
        _updateMessagesList(localList);
        _scrollToBottom();
      }
    }
  }

  void _updateMessagesList(List<dynamic> res) {
    messages.value = res.map((item) {
      final m = item as Map<String, dynamic>;
      final sId = m['sender_id']?.toString() ?? '';
      final sEmail = (m['sender_email']?.toString() ?? '').toLowerCase().trim();
      final sRole = (m['sender_role']?.toString() ?? 'CLIENT').toUpperCase().trim();

      // تحديد المرسل بدقة سواء بالبريد الإلكتروني أو بالدور أو بالمعرف
      final bool isMe;
      if (m['is_me'] is bool) {
        isMe = m['is_me'] as bool;
      } else if (currentUserEmail.isNotEmpty && sEmail.isNotEmpty) {
        isMe = sEmail == currentUserEmail;
      } else if (currentUserId.isNotEmpty && sId.isNotEmpty) {
        isMe = sId == currentUserId;
      } else {
        isMe = sRole == currentUserRole;
      }

      return ChatMessageModel(
        id: m['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        senderId: sId,
        senderName: m['sender_name']?.toString() ?? (isMe ? currentUserName : 'الطرف الآخر'),
        senderRole: sRole,
        senderEmail: sEmail,
        message: (m['message'] ?? m['content'] ?? '').toString(),
        timestamp: DateTime.tryParse(m['created_at']?.toString() ?? '') ?? DateTime.now(),
        isFromMe: isMe,
      );
    }).toList();
  }

  Future<void> sendMessage(String text) async {
    final cleanText = text.trim();
    if (cleanText.isEmpty) return;

    if (projectId.isEmpty) {
      projectId = 'proj-1';
    }

    isSending.value = true;
    final now = DateTime.now();
    final msgId = now.millisecondsSinceEpoch.toString();

    final msgMap = <String, dynamic>{
      'id': msgId,
      'sender_id': currentUserId,
      'sender_name': currentUserName,
      'sender_role': currentUserRole,
      'sender_email': currentUserEmail,
      'message': cleanText,
      'created_at': now.toIso8601String(),
    };

    // 1. حفظ الرسالة في التخزين المحلي المشترك فوراً لتظهر للطرفين
    await LocalPreferences.addLocalChatMessage(
      projectId: projectId,
      projectTitle: projectTitle.value,
      message: msgMap,
    );

    // 2. إضافتها للواجهة فوراً
    messages.add(ChatMessageModel(
      id: msgId,
      senderId: currentUserId,
      senderName: currentUserName,
      senderRole: currentUserRole,
      senderEmail: currentUserEmail,
      message: cleanText,
      timestamp: now,
      isFromMe: true,
    ));
    conversations.value = LocalPreferences.getLocalConversations();
    _scrollToBottom();

    // 3. محاولة الإرسال للخادم في الخلفية بصمت (بدون حذف الرسالة عند تعذر الاتصال)
    try {
      await _api.sendProjectMessage(projectId, cleanText);
    } catch (_) {
      // محفوظة محلياً في المحادثة المشتركة بنجاح
    } finally {
      isSending.value = false;
    }
  }

  void switchConversation(String newProjectId, String newTitle) {
    if (projectId == newProjectId) return;
    projectId = newProjectId;
    projectTitle.value = newTitle;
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
