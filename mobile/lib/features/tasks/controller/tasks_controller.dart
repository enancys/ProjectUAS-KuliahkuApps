import 'package:get/get.dart';
import '../../../core/services/api_service.dart';
import 'package:flutter/material.dart';

class TaskController extends GetxController {
  var tasks = [].obs;
  var isLoading = false.obs;

  @override
  void onInit() {
    fetchTasks();
    super.onInit();
  }

  Future<void> fetchTasks() async {
    try {
      isLoading(true);
      final res = await ApiService.dio.get('/tasks');
      tasks.value = res.data['data'];
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengambil tugas');
    } finally {
      isLoading(false);
    }
  }

  Future<void> addTask(Map<String, dynamic> data) async {
    try {
      isLoading(true);
      await ApiService.dio.post('/tasks', data: data);
      fetchTasks();
      Get.back();
      Get.snackbar('Berhasil', 'Tugas berhasil ditambahkan');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan tugas');
    } finally {
      isLoading(false);
    }
  }

  // Tambahkan method ini ke TaskController
  Future<void> updateTask(int id, Map<String, dynamic> data) async {
    try {
      isLoading(true);

      await ApiService.dio.put('/tasks/$id', data: data);

      fetchTasks(); // Refresh list
      Get.back(); // Close form
      Get.snackbar(
        'Berhasil',
        'Tugas berhasil diperbarui',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memperbarui tugas',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading(false);
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await ApiService.dio.delete('/tasks/$id');
      fetchTasks();
      Get.snackbar('Berhasil', 'Tugas berhasil dihapus');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menghapus tugas');
    }
  }

  Future<void> fetchNearDeadlineTasks() async {
    try {
      isLoading(true);
      final res = await ApiService.dio.get('/tasks/near-deadline');

      tasks.value = List<Map<String, dynamic>>.from(res.data['data']);
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengambil tugas deadline terdekat');
    } finally {
      isLoading(false);
    }
  }
}
