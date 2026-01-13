import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class MaterialController extends GetxController {
  final isLoading = false.obs;
  final materials = <Map<String, dynamic>>[].obs;

  // ID materi yang sudah didaftarkan user
  final enrolledMaterialIds = <int>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchMaterials();
    fetchMyMaterials();
  }

  List<Map<String, dynamic>> get enrolledMaterials {
    return materials.where((material) {
      final id = material['id'];
      return id != null && enrolledMaterialIds.contains(id);
    }).toList();
  }

  // =============================
  // BANK MATERI
  // =============================
  Future<void> fetchMaterials() async {
    try {
      isLoading.value = true;
      final response = await ApiService.get('/materials');
      materials.value = List<Map<String, dynamic>>.from(response.data['data']);
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  // =============================
  // MATERI SAYA
  // =============================
  Future<void> fetchMyMaterials() async {
    try {
      final response = await ApiService.get('/materials/my-materials');

      enrolledMaterialIds.value = List<int>.from(
        response.data['data'].map((m) => m['id']),
      );
    } catch (_) {}
  }

  bool isEnrolled(int materialId) {
    return enrolledMaterialIds.contains(materialId);
  }

  // =============================
  // LIST MATERI SAYA (FULL DATA)
  // =============================
  Future<List<Map<String, dynamic>>> getMyMaterials() async {
    final response = await ApiService.get('/materials/my-materials');
    return List<Map<String, dynamic>>.from(response.data['data']);
  }

  // =============================
  // DETAIL MATERI
  // =============================
  Future<Map<String, dynamic>> fetchMaterialDetail(int id) async {
    final response = await ApiService.get('/materials/$id');
    return Map<String, dynamic>.from(response.data['data']);
  }

  // =============================
  // ENROLL
  // =============================
  Future<void> enroll(int materialId) async {
    try {
      await ApiService.post('/materials/$materialId/enroll', {});
      enrolledMaterialIds.add(materialId);

      Get.snackbar('Berhasil', 'Materi berhasil didaftarkan');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  // =============================
  // UNENROLL
  // =============================
  Future<void> unenroll(int materialId) async {
    try {
      await ApiService.delete('/materials/$materialId/unenroll');
      enrolledMaterialIds.remove(materialId);

      Get.snackbar('Berhasil', 'Berhasil keluar dari materi');
    } catch (e) {
      Get.snackbar('Error', e.toString());
    }
  }

  // =============================
  // DOWNLOAD
  // =============================
  String downloadUrl(int id) {
    return '${ApiService.dio.options.baseUrl}/materials/$id/download';
  }

  // =============================
  // TUMBHNAIL
  // =============================
  String thumbnailUrl(String path) {
    final base = ApiService.dio.options.baseUrl.replaceAll('/api', '');
    return '$base/storage/$path';
  }
}
