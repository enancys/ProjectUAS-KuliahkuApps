import 'package:get/get.dart';
import '../../../core/services/api_service.dart';

class ScheduleController extends GetxController {
  var schedules = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  // ❌ Remove this line:
  // var schedulesMap = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    fetchSchedules();
    super.onInit();
  }

  Future<void> fetchSchedules() async {
    try {
      isLoading(true);
      final res = await ApiService.dio.get('/schedules');

      schedules.value = List<Map<String, dynamic>>.from(res.data['data']);
    } catch (e) {
      print('ERROR FETCH SCHEDULES: $e');
    } finally {
      isLoading(false);
    }
  }

  Future<void> addSchedule(Map<String, dynamic> data) async {
    try {
      isLoading(true);
      await ApiService.dio.post('/schedules', data: data);
      fetchSchedules();
      Get.back();
      Get.snackbar('Berhasil', 'Jadwal berhasil ditambahkan');
    } catch (_) {
      Get.snackbar('Error', 'Gagal menambahkan jadwal');
    } finally {
      isLoading(false);
    }
  }

  List<Map<String, dynamic>> get nearSchedules {
    final today = DateTime.now().weekday;

    final dayMap = {
      'Senin': 1,
      'Selasa': 2,
      'Rabu': 3,
      'Kamis': 4,
      'Jumat': 5,
      'Sabtu': 6,
      'Minggu': 7,
    };

    return schedules.where((s) {
      final day = dayMap[s['hari']];
      if (day == null) return false;

      final diff = day >= today ? day - today : (7 - today) + day;

      return diff <= 3;
    }).toList();
  }
}