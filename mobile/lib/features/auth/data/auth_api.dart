
import '../../../core/services/api_service.dart';
import '../../../core/config/api_config.dart';

class AuthApi {

  static Future<Map<String, dynamic>> login ({
    required String email,
    required String password,
  }) async {
    final response = await ApiService.dio.post(
      ApiConfig.login,
      data: {
        'email': email,
        'password': password
      },
    );
    return response.data;
  }

  static Future<Map<String, dynamic>> logout() async {
    final response = await ApiService.dio.post(
      ApiConfig.logout,
    );  
    return response.data;
  }


  // static Future<Map<String, dynamic>> getProfile() async {
  //   final response = await ApiService.dio.get(
  //     ApiConfig.users + '/me',
  //   );
  //   return response.data;
  // }
}
