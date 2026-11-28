import 'package:shared_preferences/shared_preferences.dart';

class LocalPreferences {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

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

  static String? get token => getString('auth_token') ?? getString('access_token') ?? getString('token');
  static String? get userId => getString('user_id');
  static String? get userName => getString('user_name');
  static String? get userEmail => getString('user_email');
  static String? get userRole => getString('user_role');
  static bool get isLoggedIn => token != null && token!.isNotEmpty && token != 'local_token_mock';

  static Future<void> saveAuth({
    required String token,
    required String userId,
    required String name,
    required String email,
    required String role,
  }) async {
    await setString('auth_token', token);
    await setString('access_token', token);
    await setString('token', token);
    await setString('user_id', userId);
    await setString('user_name', name);
    await setString('user_email', email);
    await setString('user_role', role);
  }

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
