import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../routes/route_names.dart';
import '../../core/storage/local_preferences.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  int? get priority => 1;

  @override
  RouteSettings? redirect(String? route) {
    final token = LocalPreferences.token;
    final isAuth = token != null && token.isNotEmpty;

    final publicRoutes = [
      RouteNames.splash,
      RouteNames.onboarding,
      RouteNames.accountType,
      RouteNames.login,
      RouteNames.register,
      RouteNames.passwordRecovery,
    ];

    if (!isAuth && !publicRoutes.contains(route)) {
      return const RouteSettings(name: RouteNames.login);
    }

    if (isAuth && (route == RouteNames.login || route == RouteNames.register)) {
      final role = LocalPreferences.userRole;
      if (role == 'CLIENT') {
        return const RouteSettings(name: RouteNames.clientDashboard);
      } else if (role == 'FREELANCER') {
        return const RouteSettings(name: RouteNames.freelancerDashboard);
      } else if (role == 'ADMIN') {
        return const RouteSettings(name: RouteNames.adminDashboard);
      }
      return const RouteSettings(name: RouteNames.clientDashboard);
    }

    return null;
  }
}
