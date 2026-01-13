import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Accept': 'application/json'},
    ),
  );

  // Getter DIO
  static Dio get dio => _dio;

  static void init() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('token');

          if(token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          String message = 'Terjadi Kesalahan';

          if(e.response != null) {
            message = e.response?.data['message'] ?? message;
          } else if(e.type == DioExceptionType.connectionTimeout) {
            message = 'Koneksi Timeout';
          } else if(e.type == DioExceptionType.receiveTimeout) {
            message = 'Server tidak merespon';
          }

          return handler.reject(
            DioException(
              requestOptions: e.requestOptions,
              response: e.response,
              message: message,
              ),
          );
        },
      ),
    );
  }

  // HTTPS METHODS

  static Future <Response> get(String path, {Map<String, dynamic>? query}) async {
    return await _dio.get(path, queryParameters: query);
  }

  static Future <Response> post(String path, dynamic data) async {
    return await _dio.post(path, data: data);
  }

  static Future <Response> put(String path, dynamic data) async {
    return await _dio.put(path, data: data);
  }

  static Future <Response> delete(String path) async {
    return await _dio.delete(path);
  }
}
