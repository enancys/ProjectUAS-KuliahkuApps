import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/tasks_controller.dart';

class NearTaskSection extends StatelessWidget {
  NearTaskSection({super.key});

  final TaskController controller = Get.find<TaskController>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const SizedBox();
      }

      if (controller.tasks.isEmpty) {
        return const SizedBox();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Deadline Tugas Terdekat',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 8),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: controller.tasks.length,
            itemBuilder: (context, index) {
              final t = controller.tasks[index];
              return _item(t);
            },
          ),
        ],
      );
    });
  }

  Widget _item(Map<String, dynamic> t) {
    final deadline = DateTime.tryParse(t['deadline']);
    final daysLeft = deadline?.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Icon(
          Icons.assignment,
          color: daysLeft != null && daysLeft <= 1 ? Colors.red : Colors.orange,
        ),
        title: Text(
          t['judul'] ?? '-',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          deadline != null ? 'Deadline: ${_formatDate(deadline)}' : '-',
        ),
        trailing: daysLeft != null
            ? Chip(
                label: Text(daysLeft == 0 ? 'Hari ini' : '$daysLeft hari'),
                backgroundColor: daysLeft <= 1 ? Colors.red : Colors.orange,
                labelStyle: const TextStyle(color: Colors.white),
              )
            : null,
      ),
    );
  }

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}/'
        '${d.year}';
  }
}
