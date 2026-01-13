import 'package:get/get.dart';
import '../../../core/services/api_service.dart';
import 'package:flutter/material.dart';

class CourseController extends GetxController {
  var courses = [].obs;
  var isLoading = false.obs;
  RxList<Map<String, dynamic>> filteredCourses = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    fetchCourses();
    super.onInit();
  }

  Future<void> fetchCourses() async {
    try {
      isLoading(true);
      final res = await ApiService.dio.get('/courses');
      courses.value = List<Map<String, dynamic>>.from(res.data['data'] ?? []);

      // Inisialisasi filteredCourses
      filteredCourses.value = List<Map<String, dynamic>>.from(courses);
    } catch (e) {
      Get.snackbar('Error', 'Gagal mengambil data mata kuliah');
    } finally {
      isLoading(false);
    }
  }

  Future<void> addCourse({
    required String namaMk,
    required String kodeMk,
    required int sks,
  }) async {
    try {
      isLoading(true);

      await ApiService.dio.post(
        '/courses',
        data: {'nama_mk': namaMk, 'kode_mk': kodeMk, 'sks': sks},
      );

      fetchCourses(); // refresh list
      Get.back(); // tutup dialog / page
      Get.snackbar('Berhasil', 'Mata kuliah berhasil ditambahkan');
    } catch (e) {
      Get.snackbar('Error', 'Gagal menambahkan mata kuliah');
    } finally {
      isLoading(false);
    }
  }

  Future<void> updateCourse({
    required int id,
    required String namaMk,
    required String kodeMk,
    required int sks,
  }) async {
    try {
      isLoading(true);

      await ApiService.dio.put(
        '/courses/$id',
        data: {'nama_mk': namaMk, 'kode_mk': kodeMk, 'sks': sks},
      );

      fetchCourses();
      Get.back();
      Get.snackbar(
        'Berhasil',
        'Mata kuliah berhasil diperbarui',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal memperbarui mata kuliah',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      isLoading(false);
    }

    Future<void> deleteCourse(int id) async {
      try {
        await ApiService.dio.delete('/courses/$id');
        fetchCourses();
        Get.snackbar('Berhasil', 'Mata kuliah dihapus');
      } catch (e) {
        Get.snackbar('Error', 'Gagal menghapus mata kuliah');
      }
    }
  }

  Future<void> deleteCourse(int id) async {
    try {
      await ApiService.dio.delete('/courses/$id');
      fetchCourses();
      Get.snackbar(
        'Berhasil',
        'Mata kuliah dihapus',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal menghapus mata kuliah',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Di CourseController

  void filterCourses({
    String searchQuery = '',
    String sortBy = 'nama',
    String sortOrder = 'asc',
    int? sks,
    int? semester,
  }) {
    var filtered = courses.where((course) {
      // Search filter
      final name = (course['nama_mk'] ?? '').toString().toLowerCase();
      final code = (course['kode_mk'] ?? '').toString().toLowerCase();
      final search = searchQuery.toLowerCase();

      bool matchesSearch =
          search.isEmpty || name.contains(search) || code.contains(search);

      // SKS filter
      bool matchesSks = sks == null || course['sks'] == sks;

      // Semester filter (optional)
      bool matchesSemester = semester == null || course['semester'] == semester;

      return matchesSearch && matchesSks && matchesSemester;
    }).toList();

    // Sorting
    filtered.sort((a, b) {
      int compare;
      switch (sortBy) {
        case 'nama':
          compare = (a['nama_mk'] ?? '').toString().compareTo(
            (b['nama_mk'] ?? '').toString(),
          );
          break;
        case 'kode':
          compare = (a['kode_mk'] ?? '').toString().compareTo(
            (b['kode_mk'] ?? '').toString(),
          );
          break;
        case 'sks':
          compare = (a['sks'] ?? 0).compareTo(b['sks'] ?? 0);
          break;
        case 'semester':
          compare = (a['semester'] ?? 0).compareTo(b['semester'] ?? 0);
          break;
        default:
          compare = 0;
      }

      return sortOrder == 'desc' ? -compare : compare;
    });

    filteredCourses.value = List<Map<String, dynamic>>.from(filtered);
  }
}
