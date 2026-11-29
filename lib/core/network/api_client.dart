// ============================================================
// api_client.dart
// عميل HTTP المركزي للتواصل مع الـ Backend (FastAPI)
// يستخدم Dio مع:
// - مهلة اتصال قصيرة (4 ثوانٍ) لتجنب التجميد عند انقطاع الشبكة
// - إضافة Authorization header تلقائياً لجميع الطلبات المصادَق عليها
// - يتجاهل Demo tokens (تبدأ بـ demo_) لأنها محلية فقط
// ============================================================

import 'package:dio/dio.dart';
import 'api_endpoints.dart';
import '../storage/local_preferences.dart';

/// عميل HTTP المركزي — نقطة الاتصال الوحيدة بالـ Backend
class ApiClient {
  late final Dio dio;

  ApiClient({String? baseUrl}) {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? ApiEndpoints.baseUrl,
        // ✅ مهل اتصال قصيرة: تمنع التجميد عند انقطاع الشبكة أو غياب الخادم
        connectTimeout: const Duration(seconds: 4),   // كانت 15 ثانية
        receiveTimeout: const Duration(seconds: 6),   // كانت 20 ثانية
        sendTimeout: const Duration(seconds: 4),      // كانت 15 ثانية
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // إضافة Interceptor لإرفاق رمز المصادقة تلقائياً
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // تحديث الـ baseUrl ديناميكياً (مهم للانتقال بين البيئات)
          options.baseUrl = ApiEndpoints.baseUrl;

          final token = LocalPreferences.token;
          // إرفاق الـ Token فقط إذا كان حقيقياً (وليس Demo token)
          if (token != null &&
              token.isNotEmpty &&
              !token.startsWith('demo_') &&
              token != 'local_token_mock') {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          // تمرير الخطأ للـ Controller الذي يتعامل معه بصمت
          return handler.next(e);
        },
      ),
    );
  }

  /// طلب GET
  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    return await dio.get(path, queryParameters: queryParameters);
  }

  /// طلب POST
  Future<Response> post(String path, {dynamic data}) async {
    return await dio.post(path, data: data);
  }

  /// طلب PUT
  Future<Response> put(String path, {dynamic data}) async {
    return await dio.put(path, data: data);
  }

  /// طلب DELETE
  Future<Response> delete(String path) async {
    return await dio.delete(path);
  }
}
