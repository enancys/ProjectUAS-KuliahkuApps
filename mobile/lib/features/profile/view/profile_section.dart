import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/profile_controller.dart';

class ProfileSection extends StatelessWidget {
  final ProfileController controller = Get.find<ProfileController>();

  ProfileSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return _loading();
      }

      final user = controller.user;

      return GestureDetector(
        onTap: () => Get.toNamed('/profile'),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              _avatar(user),
              const SizedBox(width: 12),
              _info(user),
              const Spacer(),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      );
    });
  }

  Widget _loading() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          CircleAvatar(radius: 24, backgroundColor: Colors.grey),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 14, width: 120, color: Colors.grey),
                SizedBox(height: 6),
                Container(height: 12, width: 80, color: Colors.grey),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatar(Map user) {
    final picture = user['picture'];

    return CircleAvatar(
      radius: 26,
      backgroundColor: Colors.grey[200],
      backgroundImage: picture != null ? NetworkImage(picture) : null,
      child: picture == null
          ? const Icon(Icons.person, color: Colors.black54)
          : null,
    );
  }

  Widget _info(Map user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          user['name'] ?? '-',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 2),
        Text(
          user['role'] ?? '-',
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
        ),
      ],
    );
  }
}
