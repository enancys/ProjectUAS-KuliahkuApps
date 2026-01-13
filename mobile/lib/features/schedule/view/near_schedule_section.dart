import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/schedule_controller.dart';

class NearScheduleSection extends StatelessWidget {
  NearScheduleSection({super.key});

  // Pakai instance controller yang sama seperti di binding
  final ScheduleController controller = Get.find<ScheduleController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // Debug print
      print('Inside Obx: ${controller.schedules.length}');

      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      if (controller.schedules.isEmpty) {
        return const Padding(
          padding: EdgeInsets.all(16),
          child: Text('Tidak ada jadwal terdekat'),
        );
      }

      // Map setiap schedule menjadi card
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: controller.schedules.map((schedule) {
          final course = schedule['course'] ?? {};
          final namaMK = course['nama_mk'] ?? '-';
          final hari = schedule['hari'] ?? '-';
          final jamMulai = schedule['jam_mulai'] ?? '-';
          final jamSelesai = schedule['jam_selesai'] ?? '-';

          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const Icon(Icons.schedule),
              title: Text(namaMK),
              subtitle: Text('$hari • $jamMulai - $jamSelesai'),
            ),
          );
        }).toList(),
      );
    });
  }
}
