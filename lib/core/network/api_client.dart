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
        onError: (DioException e, handler) async {
          final isConnectFailure = e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout;

          if (isConnectFailure && e.requestOptions.extra['retriedFallback'] != true) {
            final currentBase = e.requestOptions.baseUrl;
            final alternatives = ApiEndpoints.candidateBaseUrls
                .where((url) => url != currentBase)
                .toList();

            for (final altBase in alternatives) {
              try {
                final retryOpts = Options(
                  method: e.requestOptions.method,
                  headers: e.requestOptions.headers,
                  extra: {...e.requestOptions.extra, 'retriedFallback': true},
                );
                final retryDio = Dio(BaseOptions(
                  baseUrl: altBase,
                  connectTimeout: const Duration(seconds: 3),
                  receiveTimeout: const Duration(seconds: 6),
                  sendTimeout: const Duration(seconds: 4),
                ));
                final res = await retryDio.request(
                  e.requestOptions.path,
                  data: e.requestOptions.data,
                  queryParameters: e.requestOptions.queryParameters,
                  options: retryOpts,
                );
                ApiEndpoints.activeBaseUrl = altBase;
                return handler.resolve(res);
              } catch (altErr) {
                if (altErr is DioException &&
                    altErr.response != null) {
                  ApiEndpoints.activeBaseUrl = altBase;
                  return handler.reject(altErr);
                }
              }
            }
          }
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
