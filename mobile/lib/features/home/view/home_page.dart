import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/features/home/view/sections/deadline_section.dart';
import 'package:kuliahku_app/features/home/view/sections/schedule_section.dart';
import 'package:kuliahku_app/features/profile/view/widgets/profile_header.dart';
import '../../../core/config/app_routes.dart';
import '../../schedule/controller/schedule_controller.dart';
import '../../profile/controller/profile_controller.dart';
import '../../tasks/controller/tasks_controller.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_action_icon.dart';

class HomePage extends GetView<ScheduleController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProfileController profileController = Get.find<ProfileController>();
    final TaskController taskController = Get.find<TaskController>();

    return Scaffold(
      appBar: AppHeader(
        title: 'Dashboard',
        subtitle: 'Selamat datang kembali',
        icon: Icons.dashboard_rounded,
        actions: [
          AppActionIcon(
            icon: Icons.notifications_outlined,
            badge: 3,
            onPressed: () => _showNotifications(context),
          ),
          AppActionIcon(
            icon: Icons.settings_outlined,
            onPressed: () => Get.toNamed(AppRoutes.profile),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await profileController.fetchProfile();
          await controller.fetchSchedules();
          await taskController.fetchNearDeadlineTasks();
        },
        color: const Color(0xFF5E35B1),
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// PROFILE SECTION
              // _profileSection(context, profileController),
              ProfileHeader(),
              const SizedBox(height: 28),

              /// QUICK ACTIONS
              _buildQuickActions(context),

              const SizedBox(height: 28),

              /// DEADLINE SECTION
              const SizedBox(height: 16),
              DeadlineSection(controller: taskController),

              const SizedBox(height: 28),

              /// SCHEDULE SECTION
              _buildSectionTitle(context, '📅 Jadwal Hari Ini'),
              const SizedBox(height: 16),
              ScheduleSection(controller: controller),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionIcon({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onPressed,
    int? badgeCount,
    required String tooltip,
  }) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, size: 24),
          onPressed: onPressed,
          tooltip: tooltip,
          style: IconButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: Colors.grey.shade100,
            foregroundColor: Colors.grey.shade700,
          ),
        ),
        if (badgeCount != null && badgeCount > 0)
          Positioned(
            top: 8,
            right: 8,
            child: Container(
              width: 18,
              height: 18,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.red,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  badgeCount > 9 ? '9+' : badgeCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Notifikasi',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              _buildNotificationItem(
                icon: Icons.assignment_turned_in,
                title: 'Tugas baru ditambahkan',
                subtitle: 'Matematika Diskrit - Deadline 2 hari lagi',
                time: '10 menit yang lalu',
                isUnread: true,
              ),
              _buildNotificationItem(
                icon: Icons.schedule,
                title: 'Jadwal kuliah berubah',
                subtitle: 'Pemrograman Mobile pindah ke Lab 301',
                time: '1 jam yang lalu',
                isUnread: true,
              ),
              _buildNotificationItem(
                icon: Icons.menu_book,
                title: 'Materi baru tersedia',
                subtitle: 'Slide presentasi Algoritma sudah diupload',
                time: '3 jam yang lalu',
                isUnread: false,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5E35B1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNotificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required bool isUnread,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isUnread
            ? const Color(0xFF5E35B1).withOpacity(0.05)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF5E35B1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF5E35B1), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
          if (isUnread)
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  // =========== SISANYA SAMA ===========
  // (Method-method berikut sama seperti sebelumnya)

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildQuickActionItem(
                context: context,
                icon: Icons.menu_book_rounded,
                label: 'Materi',
                color: const Color(0xFF4CAF50),
                route: AppRoutes.materials,
              ),
              _buildQuickActionItem(
                context: context,
                icon: Icons.assignment_rounded,
                label: 'Tugas',
                color: const Color(0xFF2196F3),
                route: AppRoutes.tasks,
              ),
              _buildQuickActionItem(
                context: context,
                icon: Icons.schedule_rounded,
                label: 'Jadwal',
                color: const Color(0xFFFF9800),
                route: AppRoutes.schedules,
              ),
              _buildQuickActionItem(
                context: context,
                icon: Icons.person_rounded,
                label: 'Profil',
                color: const Color(0xFF9C27B0),
                route: AppRoutes.profile,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required String route,
  }) {
    return GestureDetector(
      onTap: () => Get.toNamed(route),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withOpacity(0.2), width: 1),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w800,
        color: Colors.black87,
        letterSpacing: -0.3,
      ),
    );
  }
}
