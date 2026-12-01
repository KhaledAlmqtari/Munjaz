import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// LocalPreferences - إدارة التفضيلات والبيانات المحلية
///
/// فئة ثابتة (static) تُدار عبر SharedPreferences لحفظ:
/// - بيانات المصادقة (token, userId, role)
/// - تفضيلات المستخدم (theme, onboarding)
/// - الدور المؤقت أثناء التسجيل (pending_role)
/// - سجل الحسابات المسجلة محلياً للتحقق عند عدم توفر الخادم
///
/// ملاحظات الأمان:
/// - لا تُخزّن كلمات المرور كنص صريح أبداً (تُحفظ بصيغة Hash مملّحة)
/// - تُمسح بيانات الجلسة النشطة عند تسجيل الخروج مع الإبقاء على الحسابات المسجلة
class LocalPreferences {
  static SharedPreferences? _prefs;
  static const String _accountsKey = 'registered_accounts';

  /// تهيئة SharedPreferences — يجب استدعاؤها قبل أي عملية أخرى
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ─── عمليات القراءة والكتابة الأساسية ───

  static Future<bool> setString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }

  static String? getString(String key) {
    return _prefs?.getString(key);
  }

  static Future<bool> setBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }

  static bool? getBool(String key) {
    return _prefs?.getBool(key);
  }

  static Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }

  // ─── خصائص الجلسة (Auth Session Properties) ───

  /// جلب التوكن من أي مفتاح ممكن (auth_token، access_token، token)
  static String? get token =>
      getString('auth_token') ?? getString('access_token') ?? getString('token');

  static String? get userId => getString('user_id');
  static String? get userName => getString('user_name');
  static String? get userEmail => getString('user_email');

  /// جلب الدور دائماً بـ lowercase للمقارنة الآمنة
  static String? get userRole => getString('user_role')?.toLowerCase().trim();

  /// المستخدم مسجّل إذا كان التوكن موجوداً وغير فارغ
  static bool get isLoggedIn {
    final t = token;
    return t != null && t.isNotEmpty;
  }

  // ─── حفظ ومسح بيانات المصادقة ───

  /// حفظ جميع بيانات الجلسة عند تسجيل الدخول أو إنشاء الحساب
  /// الدور يُحفظ دائماً بـ lowercase لضمان التوافق مع الـ middleware
  static Future<void> saveAuth({
    required String token,
    required String userId,
    required String name,
    required String email,
    required String role,
  }) async {
    final normalizedRole = role.toLowerCase().trim();
    await setString('auth_token', token);
    await setString('access_token', token);
    await setString('token', token);
    await setString('user_id', userId);
    await setString('user_name', name);
    await setString('user_email', email);
    await setString('user_role', normalizedRole);
  }

  /// مسح جميع بيانات الجلسة عند تسجيل الخروج
  static Future<void> clearAuth() async {
    await remove('auth_token');
    await remove('access_token');
    await remove('token');
    await remove('user_id');
    await remove('user_name');
    await remove('user_email');
    await remove('user_role');
  }

  // ─── إدارة الحسابات المسجلة محلياً (للتحقق الحقيقي بدون بيانات وهمية) ───

  /// دالة تجزئة مملّحة (Salted Hash) لعدم تخزين كلمة المرور كنص صريح
  static String _hashPassword(String email, String password) {
    final normalizedEmail = email.toLowerCase().trim();
    final bytes = utf8.encode('munjiz_salt_v1:$normalizedEmail:$password');
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final b in bytes) {
      h1 ^= b;
      h1 = (h1 * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 << 5) ^ (h2 >> 2) ^ b) & 0xFFFFFFFF;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  static List<Map<String, dynamic>> _readAccounts() {
    final raw = getString(_accountsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeAccounts(List<Map<String, dynamic>> accounts) async {
    await setString(_accountsKey, jsonEncode(accounts));
  }

  /// التحقق من وجود حساب مسجل بهذا البريد الإلكتروني
  static bool hasRegisteredAccount(String email) {
    return findLocalAccount(email) != null;
  }

  /// البحث عن حساب مسجل بالبريد الإلكتروني
  static Map<String, dynamic>? findLocalAccount(String email) {
    final normalized = email.toLowerCase().trim();
    final accounts = _readAccounts();
    for (final acc in accounts) {
      if ((acc['email']?.toString().toLowerCase().trim() ?? '') == normalized) {
        return acc;
      }
    }
    return null;
  }

  /// تسجيل حساب جديد محلياً (يُستدعى عند إنشاء الحساب)
  static Future<Map<String, dynamic>> registerLocalAccount({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? id,
  }) async {
    final normalizedEmail = email.toLowerCase().trim();
    final normalizedRole = role.toLowerCase().trim();
    final accounts = _readAccounts();

    // إزالة أي سجل قديم بنفس البريد عند المزامنة من الـ API
    accounts.removeWhere(
      (acc) => (acc['email']?.toString().toLowerCase().trim() ?? '') == normalizedEmail,
    );

    final account = <String, dynamic>{
      'id': (id != null && id.isNotEmpty)
          ? id
          : 'usr_${DateTime.now().millisecondsSinceEpoch}',
      'full_name': name.trim(),
      'email': normalizedEmail,
      'phone': phone?.trim() ?? '',
      'role': normalizedRole,
      'password_hash': _hashPassword(normalizedEmail, password),
      'created_at': DateTime.now().toIso8601String(),
    };

    accounts.add(account);
    await _writeAccounts(accounts);
    return account;
  }

  /// التحقق من تطابق كلمة المرور مع الحساب المسجل محلياً
  static bool verifyLocalAccountPassword(String email, String password) {
    final acc = findLocalAccount(email);
    if (acc == null) return false;
    final expectedHash = acc['password_hash']?.toString() ?? '';
    return expectedHash == _hashPassword(email, password);
  }

  /// تحديث كلمة المرور لحساب مسجل محلياً (بعد استعادة كلمة المرور عبر OTP)
  static Future<bool> updateLocalAccountPassword(String email, String newPassword) async {
    final normalizedEmail = email.toLowerCase().trim();
    final accounts = _readAccounts();
    var updated = false;
    for (final acc in accounts) {
      if ((acc['email']?.toString().toLowerCase().trim() ?? '') == normalizedEmail) {
        acc['password_hash'] = _hashPassword(normalizedEmail, newPassword);
        updated = true;
        break;
      }
    }
    if (updated) {
      await _writeAccounts(accounts);
    }
    return updated;
  }

  // ─── إدارة المشاريع المحلية ───

  static const String _projectsKey = 'local_projects';

  /// جلب قائمة المشاريع المحفوظة محلياً
  static List<Map<String, dynamic>> getLocalProjects() {
    final raw = getString(_projectsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// حفظ مشروع جديد محلياً ليظهر في لوحة التحكم والدردشة
  static Future<void> saveLocalProject(Map<String, dynamic> project) async {
    final projects = getLocalProjects();
    final id = project['id']?.toString() ?? '';
    projects.removeWhere((p) => p['id']?.toString() == id);
    projects.insert(0, project);
    await setString(_projectsKey, jsonEncode(projects));
  }

  /// تحديث حالة ونسبة إنجاز مشروع محفوظ محلياً
  static Future<void> updateLocalProjectStatus(
    String projectId, {
    required String status,
    int? progress,
  }) async {
    final projects = getLocalProjects();
    final idx = projects.indexWhere((p) => p['id']?.toString() == projectId);
    if (idx >= 0) {
      projects[idx]['status'] = status;
      if (progress != null) {
        projects[idx]['progress'] = progress;
      }
      await setString(_projectsKey, jsonEncode(projects));
    }
  }

  // ─── إدارة الدردشة المشتركة بين المستقل وصاحب المشروع ───

  static const String _conversationsKey = 'local_chat_conversations';

  /// جلب قائمة المحادثات النشطة المشتركة بين الطرفين
  static List<Map<String, dynamic>> getLocalConversations() {
    final raw = getString(_conversationsKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        if (decoded.isNotEmpty) {
          return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
        }
      } catch (_) {}
    }

    // محادثة افتراضية للمشروع النشط بحيث يجدها كل من المستقل وصاحب المشروع
    return [
      {
        'project_id': 'proj-1',
        'project_title': 'تطبيق إدارة العقارات والمستأجرين',
        'other_user_name': 'أحمد محمود السالمي',
        'other_user_role': 'مستقل',
        'last_message': 'ابدأ المحادثة حول تفاصيل المشروع',
        'last_message_time': 'الآن',
      },
    ];
  }

  /// جلب رسائل مشروع معين من التخزين المشترك
  static List<Map<String, dynamic>> getLocalChatMessages(String projectId) {
    final raw = getString('chat_messages_$projectId');
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  /// إضافة رسالة جديدة لمحادثة المشروع وتحديث قائمة المحادثات
  static Future<void> addLocalChatMessage({
    required String projectId,
    required String projectTitle,
    required Map<String, dynamic> message,
  }) async {
    final msgs = getLocalChatMessages(projectId);
    msgs.add(message);
    await setString('chat_messages_$projectId', jsonEncode(msgs));

    // تحديث آخر رسالة في قائمة المحادثات
    final convs = getLocalConversations();
    final now = DateTime.now();
    final timeLabel =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final idx = convs.indexWhere((c) => c['project_id']?.toString() == projectId);
    final updatedConv = {
      'project_id': projectId,
      'project_title': projectTitle.isNotEmpty ? projectTitle : 'محادثة المشروع',
      'other_user_name': message['sender_name'] ?? 'مشارك في المشروع',
      'other_user_role':
          (message['sender_role']?.toString().toUpperCase() == 'CLIENT')
              ? 'صاحب المشروع'
              : 'مستقل',
      'last_message': message['message'] ?? '',
      'last_message_time': timeLabel,
    };

    if (idx >= 0) {
      convs[idx] = updatedConv;
    } else {
      convs.insert(0, updatedConv);
    }
    await setString(_conversationsKey, jsonEncode(convs));
  }
}
