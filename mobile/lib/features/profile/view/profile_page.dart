import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/core/widgets/app_header.dart';
import 'package:shimmer/shimmer.dart';
import '../controller/profile_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage>
    with SingleTickerProviderStateMixin {
  final ProfileController controller = Get.put(ProfileController());

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 30), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOutCubic),
          ),
        );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Widget _buildProfileHeader(Map<dynamic, dynamic> user, BuildContext context) {
    final String name = (user['name']?.toString() ?? '-').trim();
    final String email = (user['email']?.toString() ?? '-').trim();
    final String? imageUrl = user['picture']?.toString();
    final String role = (user['role']?.toString() ?? '-').trim();

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 16), // Reduced margins
        padding: const EdgeInsets.all(20), // Reduced padding
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20), // Slightly smaller
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primary.withOpacity(0.8),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 1,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                Container(
                  width: 90, // Reduced from 100
                  height: 90,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: imageUrl != null && imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                _buildInitialsAvatar(name),
                          )
                        : _buildInitialsAvatar(name),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.camera_alt_rounded,
                    size: 16, // Reduced
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20), // Reduced
            AnimatedOpacity(
              opacity: _fadeAnimation.value,
              duration: const Duration(milliseconds: 800),
              child: Column(
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22, // Reduced
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  if (role.isNotEmpty && role != '-')
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        role.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11, // Reduced
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 14, // Reduced
                      color: Colors.white.withOpacity(0.9),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialsAvatar(String name) {
    final initials = name.isNotEmpty && name != '-'
        ? name
              .split(' ')
              .where((word) => word.isNotEmpty)
              .take(2)
              .map((word) => word[0])
              .join()
              .toUpperCase()
        : '?';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.9),
            Colors.white.withOpacity(0.7),
          ],
        ),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          initials,
          style: const TextStyle(
            fontSize: 32, // Reduced
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required BuildContext context,
  }) {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ), // Reduced
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16), // Reduced
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () {
              Get.snackbar(
                title,
                value,
                backgroundColor: color.withOpacity(0.9),
                colorText: Colors.white,
                snackPosition: SnackPosition.TOP,
                duration: const Duration(seconds: 2),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16), // Reduced
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.2), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10), // Reduced
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 20), // Reduced
                  ),
                  const SizedBox(width: 14), // Reduced
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 12, // Reduced
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                            letterSpacing: 0.3,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: const TextStyle(
                            fontSize: 15, // Reduced
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required Color color,
  }) {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 6,
        ), // Reduced
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16), // Reduced
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(16), // Reduced
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color.withOpacity(0.1), width: 1.5),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10), // Reduced
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 20), // Reduced
                  ),
                  const SizedBox(width: 14), // Reduced
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15, // Reduced
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13, // Reduced
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: color,
                    size: 20,
                  ), // Reduced
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      padding: const EdgeInsets.all(16), // Reduced
      children: [
        Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            height: 180, // Reduced
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        const SizedBox(height: 16), // Reduced
        ...List.generate(
          4,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 10), // Reduced
            child: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                height: 70, // Reduced
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showLogoutDialog() {
    Get.dialog(
      ScaleTransition(
        scale: Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        ),
        child: AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), // Reduced
          ),
          title: Column(
            children: [
              Container(
                width: 56, // Reduced
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.logout_rounded,
                  size: 28, // Reduced
                  color: Colors.red.shade600,
                ),
              ),
              const SizedBox(height: 12), // Reduced
              const Text(
                'Konfirmasi Logout',
                style: TextStyle(
                  fontSize: 18, // Reduced
                  fontWeight: FontWeight.w700,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin keluar dari akun? Anda perlu login kembali untuk mengakses aplikasi.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
              height: 1.5,
            ), // Reduced
          ),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ), // Reduced
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10), // Reduced
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        fontSize: 14, // Reduced
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10), // Reduced
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      Get.find<ProfileController>().logout();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 12,
                      ), // Reduced
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10), // Reduced
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 14, // Reduced
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: 'Profil',
        subtitle: 'Informasi akun',
        icon: Icons.person_rounded,
      ),
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        // ADDED SafeArea
        bottom: false,
        child: Obx(() {
          if (controller.isLoading.value) {
            return _buildLoadingState();
          }

          final user = controller.user;
          final String nim = (user['nim']?.toString() ?? '-').trim();
          final String phone = (user['phone']?.toString() ?? '-').trim();
          final String address = (user['address']?.toString() ?? '-').trim();
          final String joinDate = (user['created_at']?.toString() ?? '-')
              .trim();

          final hasInfo =
              nim != '-' || phone != '-' || address != '-' || joinDate != '-';

          return RefreshIndicator(
            onRefresh: () async {
              await controller.fetchProfile();
              return Future.delayed(const Duration(milliseconds: 300));
            },
            color: Theme.of(context).colorScheme.primary,
            backgroundColor: Colors.white,
            displacement: 30, // Reduced
            child: SingleChildScrollView(
              // CHANGED from ListView
              physics: const BouncingScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Profile Header
                  _buildProfileHeader(user, context),

                  const SizedBox(height: 16), // Reduced
                  // Info Cards Section
                  if (hasInfo)
                    SlideTransition(
                      position: _slideAnimation,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Informasi Pribadi',
                          style: TextStyle(
                            fontSize: 17, // Reduced
                            fontWeight: FontWeight.w700,
                            color: Colors.grey.shade800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ),
                  if (nim != '-')
                    _buildInfoCard(
                      icon: Icons.school_rounded,
                      title: 'NIM',
                      value: nim,
                      color: Colors.blue,
                      context: context,
                    ),
                  if (phone != '-')
                    _buildInfoCard(
                      icon: Icons.phone_rounded,
                      title: 'Telepon',
                      value: phone,
                      color: Colors.green,
                      context: context,
                    ),
                  if (address != '-')
                    _buildInfoCard(
                      icon: Icons.location_on_rounded,
                      title: 'Alamat',
                      value: address,
                      color: Colors.orange,
                      context: context,
                    ),
                  if (joinDate != '-')
                    _buildInfoCard(
                      icon: Icons.calendar_month_rounded,
                      title: 'Bergabung',
                      value: joinDate,
                      color: Colors.purple,
                      context: context,
                    ),

                  const SizedBox(height: 16), // Reduced
                  // Action Cards Section
                  SlideTransition(
                    position: _slideAnimation,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(
                        'Pengaturan Akun',
                        style: TextStyle(
                          fontSize: 17, // Reduced
                          fontWeight: FontWeight.w700,
                          color: Colors.grey.shade800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                  ),
                  _buildActionCard(
                    icon: Icons.edit_rounded,
                    title: 'Edit Profile',
                    subtitle: 'Ubah data profil Anda',
                    color: Theme.of(context).colorScheme.primary,
                    onTap: () {
                      Get.snackbar(
                        'Edit Profile',
                        'Fitur akan segera tersedia',
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.TOP,
                        duration: const Duration(seconds: 2),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.lock_rounded,
                    title: 'Ganti Password',
                    subtitle: 'Perbarui kata sandi akun',
                    color: Colors.blue,
                    onTap: () {
                      Get.snackbar(
                        'Ganti Password',
                        'Fitur akan segera tersedia',
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.TOP,
                        duration: const Duration(seconds: 2),
                      );
                    },
                  ),
                  _buildActionCard(
                    icon: Icons.notifications_rounded,
                    title: 'Notifikasi',
                    subtitle: 'Atur preferensi notifikasi',
                    color: Colors.orange,
                    onTap: () {
                      Get.snackbar(
                        'Notifikasi',
                        'Fitur akan segera tersedia',
                        backgroundColor: Colors.black87,
                        colorText: Colors.white,
                        snackPosition: SnackPosition.TOP,
                        duration: const Duration(seconds: 2),
                      );
                    },
                  ),

                  const SizedBox(height: 24), // Reduced
                  // Logout Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ScaleTransition(
                      scale: _scaleAnimation,
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _showLogoutDialog,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: Colors.red,
                            padding: const EdgeInsets.symmetric(
                              vertical: 16, // Reduced
                              horizontal: 20, // Reduced
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                14,
                              ), // Reduced
                              side: BorderSide(
                                color: Colors.red.shade200,
                                width: 1.5, // Reduced
                              ),
                            ),
                            elevation: 0,
                            shadowColor: Colors.red.shade100,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.logout_rounded, size: 20), // Reduced
                              const SizedBox(width: 10), // Reduced
                              const Text(
                                'Logout',
                                style: TextStyle(
                                  fontSize: 15, // Reduced
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Bottom spacing for SafeArea
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 16),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
