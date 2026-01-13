import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/config/app_routes.dart';

class MenuItem {
  final String title;
  final IconData icon;
  final String route;
  final Color color;
  final Color iconColor;
  final String description;

  const MenuItem({
    required this.title,
    required this.icon,
    required this.route,
    this.color = Colors.white,
    this.iconColor = const Color(0xFF5E35B1),
    this.description = '',
  });
}

final List<MenuItem> menuItems = [
  MenuItem(
    title: 'Materi',
    icon: Icons.menu_book_rounded,
    route: AppRoutes.materials,
    color: const Color(0xFFE3F2FD),
    iconColor: const Color(0xFF1976D2),
    description: 'Bahan ajar & modul',
  ),
  MenuItem(
    title: 'Tugas',
    icon: Icons.assignment_turned_in_rounded,
    route: AppRoutes.tasks,
    color: const Color(0xFFF3E5F5),
    iconColor: const Color(0xFF7B1FA2),
    description: 'Daftar pekerjaan',
  ),
  MenuItem(
    title: 'Jadwal',
    icon: Icons.schedule_rounded,
    route: AppRoutes.schedules,
    color: const Color(0xFFE8F5E9),
    iconColor: const Color(0xFF388E3C),
    description: 'Kalender akademik',
  ),
  MenuItem(
    title: 'Mata Kuliah',
    icon: Icons.school_rounded,
    route: AppRoutes.courses,
    color: const Color(0xFFFFF3E0),
    iconColor: const Color(0xFFF57C00),
    description: 'Daftar matkul',
  ),
];

class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    // Responsive calculation
    final crossAxisCount = screenWidth > 600 ? 3 : 2;
    final childAspectRatio = screenHeight > 800 ? 1.15 : 1.0;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
          SliverAppBar(
            expandedHeight: screenHeight * 0.22,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              expandedTitleScale: 1.4,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Text(
                'Semua Menu',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDarkMode
                        ? [Colors.grey.shade900, Colors.grey.shade800]
                        : [Colors.white, Colors.grey.shade100],
                  ),
                ),
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
          ),

          // Info section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Text(
                'Akses cepat ke semua fitur aplikasi',
                style: TextStyle(
                  fontSize: 14,
                  color: isDarkMode
                      ? Colors.grey.shade400
                      : Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

          // Grid Menu
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final item = menuItems[index];
                return SizedBox(height: 180, child: MenuCard(item: item));
              }, childCount: menuItems.length),
            ),
          ),

          // Bottom spacing
          const SliverToBoxAdapter(child: SizedBox(height: 40)),
        ],
      ),
    );
  }
}

class MenuCard extends StatefulWidget {
  final MenuItem item;

  const MenuCard({super.key, required this.item});

  @override
  State<MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<MenuCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rippleAnimation;
  late Animation<Color?> _rippleColorAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.95), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.5,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _rippleColorAnimation = ColorTween(
      begin: widget.item.iconColor.withOpacity(0),
      end: widget.item.iconColor.withOpacity(0.2),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);

    // Play ripple animation
    _controller.reverse().then((_) {
      // Tunggu sebentar untuk efek visual sebelum navigasi
      Future.delayed(const Duration(milliseconds: 100), () {
        // Navigasi dengan GetX
        Get.toNamed(widget.item.route);
      });
    });
  }


  void _onTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      // ← TAMBAHKAN RETURN DI SINI
      onTap: () {
        Get.toNamed(widget.item.route);
      },
      onTapDown: (_) => _onTapDown(TapDownDetails()),
      onTapCancel: _onTapCancel,
      splashColor: widget.item.iconColor.withOpacity(0.15),
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              // Main card
              Transform.scale(
                scale: _scaleAnimation.value,
                child: Container(
                  clipBehavior: Clip.hardEdge,
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.grey.shade800
                        : widget.item.color,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.grey.shade700
                          : Colors.grey.shade200,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                      // Glow effect saat ditekan
                      if (_isPressed)
                        BoxShadow(
                          color: widget.item.iconColor.withOpacity(0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                        ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Icon section
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: widget.item.iconColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: _isPressed
                                ? [
                                    BoxShadow(
                                      color: widget.item.iconColor.withOpacity(
                                        0.3,
                                      ),
                                      blurRadius: 15,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: Icon(
                              widget.item.icon,
                              size: 24,
                              color: widget.item.iconColor,
                            ),
                          ),
                        ),

                        // Text section
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(height: 8),
                              Text(
                                widget.item.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isDarkMode
                                      ? Colors.white
                                      : Colors.grey.shade900,
                                  letterSpacing: -0.2,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.item.description.isNotEmpty
                                    ? widget.item.description
                                    : 'Akses ${widget.item.title.toLowerCase()}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDarkMode
                                      ? Colors.grey.shade400
                                      : Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),

                        // Chevron indicator
                        Align(
                          alignment: Alignment.bottomRight,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: widget.item.iconColor.withOpacity(
                                _isPressed ? 0.2 : 0.1,
                              ),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.chevron_right_rounded,
                                size: 16,
                                color: widget.item.iconColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Ripple effect overlay
              if (_controller.status == AnimationStatus.forward ||
                  _controller.status == AnimationStatus.reverse)
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return CustomPaint(
                          painter: _RipplePainter(
                            center: const Offset(24, 24),
                            radius: _rippleAnimation.value * 100,
                            color:
                                _rippleColorAnimation.value ??
                                Colors.transparent,
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RipplePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color? color;

  _RipplePainter({
    required this.center,
    required this.radius,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (color == null || color!.alpha == 0) return;

    final paint = Paint()
      ..color = color!
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _RipplePainter oldDelegate) {
    return center != oldDelegate.center ||
        radius != oldDelegate.radius ||
        color != oldDelegate.color;
  }
}
