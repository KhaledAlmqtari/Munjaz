import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/route_names.dart';
import '../../core/storage/local_preferences.dart';

/// AuthMiddleware - وسيط التحقق من المصادقة وإعادة التوجيه
///
/// يتحقق من وجود رمز مصادقة صالح ويعيد توجيه المستخدم للصفحة المناسبة.
/// ملاحظة: يستخدم مقارنة غير حساسة لحالة الأحرف للتعامل مع الأدوار
/// التي قد تكون مخزنة بأحرف كبيرة أو صغيرة.
class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final token = LocalPreferences.token;
    // يعتبر المستخدم مسجلاً إذا كان التوكن موجوداً وغير فارغ
    final isAuth = token != null && token.isNotEmpty;

    // الصفحات العامة التي لا تتطلب مصادقة
    final publicRoutes = [
      RouteNames.splash,
      RouteNames.onboarding,
      RouteNames.accountType,
      RouteNames.chooseAccountType,
      RouteNames.login,
      RouteNames.register,
      RouteNames.passwordRecovery,
    ];

    // إذا لم يكن المستخدم مسجلاً وحاول الوصول لصفحة محمية → أعد توجيهه لتسجيل الدخول
    if (!isAuth && !publicRoutes.contains(route)) {
      return const RouteSettings(name: RouteNames.login);
    }

    // إذا كان المستخدم مسجلاً وحاول الوصول لصفحة login أو register → أعد توجيهه للوحة التحكم
    if (isAuth && (route == RouteNames.login || route == RouteNames.register)) {
      return _dashboardForRole(LocalPreferences.userRole);
    }

    // التحقق من صلاحية الدور للوصول للمسار المطلوب
    if (isAuth && route != null) {
      final role = (LocalPreferences.userRole ?? 'client').toLowerCase().trim();
      if (route.startsWith('/admin') && role != 'admin') {
        return _dashboardForRole(role);
      }
      if (route.startsWith('/freelancer') && role != 'freelancer' && role != 'admin') {
        return _dashboardForRole(role);
      }
      if (route.startsWith('/client') && role != 'client' && role != 'admin') {
        return _dashboardForRole(role);
      }
    }

    return null; // لا إعادة توجيه — المسار مسموح به
  }

  RouteSettings _dashboardForRole(String? rawRole) {
    final role = (rawRole ?? 'client').toLowerCase().trim();
    if (role == 'admin') {
      return const RouteSettings(name: RouteNames.adminDashboard);
    } else if (role == 'freelancer') {
      return const RouteSettings(name: RouteNames.freelancerDashboard);
    }
    return const RouteSettings(name: RouteNames.clientDashboard);
  }
}
