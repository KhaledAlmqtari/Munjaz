import 'package:shared_preferences/shared_preferences.dart';

/// LocalPreferences - إدارة التفضيلات والبيانات المحلية
///
/// فئة ثابتة (static) تُدار عبر SharedPreferences لحفظ:
/// - بيانات المصادقة (token, userId, role)
/// - تفضيلات المستخدم (theme, onboarding)
/// - الدور المؤقت أثناء التسجيل (pending_role)
///
/// ملاحظات الأمان:
/// - لا تُخزّن كلمات المرور أبداً
/// - تُمسح جميع بيانات الجلسة عند تسجيل الخروج
class LocalPreferences {
  static SharedPreferences? _prefs;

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
  /// ملاحظة: نقبل توكنات Demo (demo_token_*) كجلسة صالحة للعرض التوضيحي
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
}
