import 'package:get/get.dart';
import '../data/auth_api.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  var isLoading = false.obs;

  Future<void> login(String email, String password) async {
    try {
      isLoading(true);

      final res = await AuthApi.login(email: email, password: password);
      // final token = res['data']['token'];
      final token = res['token'];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);

      Get.offAllNamed('/main');
    } catch (e) {
      Get.snackbar("Login gagal", 'Email atau password salah');
    } finally {
      isLoading(false);
    }
  }

  Future<void> logout() async {
    await AuthApi.logout();

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');

    Get.offAllNamed('/login');
  }
}
