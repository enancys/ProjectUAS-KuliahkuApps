import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/api_service.dart';

class ProfileController extends GetxController {
  var isLoading = false.obs;
  final RxMap<String, dynamic> user = <String, dynamic>{}.obs;

  @override
  void onInit() {
    fetchProfile();
    super.onInit();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading(true);
      final res = await ApiService.dio.get('/me');
      user.value = res.data['data'];
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengambil data profile');
    } finally {
      isLoading(false);
    }
  }

  Future<void> logout() async {
    try {
      await ApiService.dio.post('/logout');

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('token');

      Get.offAllNamed('/login');
    } catch (e) {
      Get.snackbar('Error', 'Gagal logout');
    }
  }
}
