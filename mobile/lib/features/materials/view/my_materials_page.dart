import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/core/config/app_routes.dart';
import '../controller/material_controller.dart';

class MyMaterialsPage extends StatefulWidget {
  const MyMaterialsPage({super.key});

  @override
  State<MyMaterialsPage> createState() => _MyMaterialsPageState();
}

class _MyMaterialsPageState extends State<MyMaterialsPage>
    with SingleTickerProviderStateMixin {
  final MaterialController controller = Get.find<MaterialController>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideUpAnimation;

  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;
  bool _isLoading = true;
  List<Map<String, dynamic>> _myMaterials = [];

  static const double _smallScreenBreakpoint = 600;
  static const double _verySmallScreenBreakpoint = 400;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _setupScrollListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadMyMaterials();
    });
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _slideUpAnimation = Tween<double>(begin: 20.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.offset > 200 && !_showScrollToTop) {
        setState(() {
          _showScrollToTop = true;
        });
      } else if (_scrollController.offset <= 200 && _showScrollToTop) {
        setState(() {
          _showScrollToTop = false;
        });
      }
    });
  }

  Future<void> _loadMyMaterials() async {
    try {
      setState(() => _isLoading = true);
      _myMaterials = await controller.getMyMaterials();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_myMaterials.isNotEmpty) {
          _animationController.forward();
        }
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  double _getResponsiveFontSize(double baseSize, BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth < _verySmallScreenBreakpoint) {
      return baseSize * 0.85;
    } else if (screenWidth < _smallScreenBreakpoint) {
      return baseSize * 0.9;
    }
    return baseSize;
  }

  IconData _getFileIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf;
      case 'doc':
      case 'docx':
        return Icons.description;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow;
      case 'xls':
      case 'xlsx':
        return Icons.table_chart;
      default:
        return Icons.insert_drive_file;
    }
  }

  Color _getFileColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFF44336);
      case 'doc':
      case 'docx':
        return const Color(0xFF2196F3);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFFF9800);
      case 'xls':
      case 'xlsx':
        return const Color(0xFF4CAF50);
      default:
        return const Color(0xFF757575);
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    final isVerySmallScreen =
        MediaQuery.of(context).size.width < _verySmallScreenBreakpoint;
    final isSmallScreen =
        MediaQuery.of(context).size.width < _smallScreenBreakpoint;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(isVerySmallScreen ? 16 : 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: isVerySmallScreen ? 80 : 120,
              height: isVerySmallScreen ? 80 : 120,
              decoration: BoxDecoration(
                color: Colors.grey[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.bookmark_outline,
                size: isVerySmallScreen ? 40 : 56,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            Text(
              'Materi Saya Kosong',
              style: TextStyle(
                fontSize: _getResponsiveFontSize(
                  isVerySmallScreen ? 18 : 20,
                  context,
                ),
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 8 : 12),
            Text(
              'Silakan daftar materi dari Bank Materi terlebih dahulu',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: _getResponsiveFontSize(
                  isVerySmallScreen ? 13 : 15,
                  context,
                ),
                color: Colors.grey[600],
              ),
            ),
            SizedBox(height: isVerySmallScreen ? 16 : 24),
            ElevatedButton(
              onPressed: () {
                Get.back();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black87,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: isVerySmallScreen ? 24 : 32,
                  vertical: isVerySmallScreen ? 12 : 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    isVerySmallScreen ? 8 : 10,
                  ),
                ),
              ),
              child: Text(
                'Ke Bank Materi',
                style: TextStyle(
                  fontSize: _getResponsiveFontSize(
                    isVerySmallScreen ? 14 : 15,
                    context,
                  ),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final isVerySmallScreen =
        MediaQuery.of(context).size.width < _verySmallScreenBreakpoint;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: isVerySmallScreen ? 50 : 60,
            height: isVerySmallScreen ? 50 : 60,
            decoration: BoxDecoration(
              color: Colors.grey[50],
              shape: BoxShape.circle,
            ),
            child: const CircularProgressIndicator(
              strokeWidth: 2.5,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.black54),
            ),
          ),
          SizedBox(height: isVerySmallScreen ? 16 : 20),
          Text(
            'Memuat Materi...',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(
                isVerySmallScreen ? 14 : 16,
                context,
              ),
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  /// =======================
  /// THUMBNAIL PLACEHOLDER (SAMA SEPERTI DI MaterialsPage)
  /// =======================
  Widget _filePlaceholder(String? tipe) {
    final icon = _getFileIcon(tipe);
    final color = _getFileColor(tipe);

    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Icon(icon, color: color),
    );
  }

  Widget _buildMaterialCard(
    Map<String, dynamic> material,
    BuildContext context,
  ) {
    final id = material['id'];
    final judul = material['judul']?.toString() ?? '-';
    final uploader = material['uploader']?['name']?.toString() ?? '-';
    final tipe = material['tipe']?.toString() ?? 'pdf';
    final tanggal = material['created_at']?.toString() ?? '-';
    final thumbnail = material['thumbnail']; // AMBIL THUMBNAIL DARI DATA

    final isVerySmallScreen =
        MediaQuery.of(context).size.width < _verySmallScreenBreakpoint;
    final horizontalMargin = isVerySmallScreen ? 8 : 12;

    // Ukuran thumbnail responsive
    final thumbnailSize = isVerySmallScreen ? 50.0 : 60.0;

    return Transform.translate(
      offset: Offset(0, _slideUpAnimation.value),
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: horizontalMargin.toDouble(),
          vertical: isVerySmallScreen ? 4 : 6,
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
          elevation: 0,
          child: InkWell(
            onTap: () {
              Get.toNamed(AppRoutes.materialDetail, arguments: material);
            },
            borderRadius: BorderRadius.circular(isVerySmallScreen ? 12 : 16),
            child: Container(
              padding: EdgeInsets.all(isVerySmallScreen ? 12 : 16),
              constraints: BoxConstraints(
                minHeight: isVerySmallScreen ? 100 : 110,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(
                  isVerySmallScreen ? 12 : 16,
                ),
                border: Border.all(
                  color: Colors.grey[100]!,
                  width: isVerySmallScreen ? 1.2 : 1.5,
                ),
              ),
              child: Row(
                children: [
                  /// =======================
                  /// THUMBNAIL SECTION (SAMA SEPERTI DI MaterialsPage)
                  /// =======================
                  Stack(
                    children: [
                      // THUMBNAIL CONTAINER
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: thumbnail != null
                            ? Image.network(
                                controller.thumbnailUrl(thumbnail),
                                width: thumbnailSize,
                                height: thumbnailSize,
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, progress) {
                                  if (progress == null) return child;
                                  return SizedBox(
                                    width: thumbnailSize,
                                    height: thumbnailSize,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              _getFileColor(tipe),
                                            ),
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (_, __, ___) {
                                  return _filePlaceholder(tipe);
                                },
                              )
                            : _filePlaceholder(tipe),
                      ),

                      // BOOKMARK BADGE (Khusus MyMaterialsPage)
                      Positioned(
                        top: -4,
                        right: -4,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.bookmark,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(width: isVerySmallScreen ? 12 : 16),

                  /// =======================
                  /// MATERIAL DETAILS
                  /// =======================
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Title
                        Text(
                          judul,
                          style: TextStyle(
                            fontSize: _getResponsiveFontSize(
                              isVerySmallScreen ? 14 : 16,
                              context,
                            ),
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                            height: 1.4,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: isVerySmallScreen ? 2 : 4),

                        // Uploader and Date
                        Row(
                          children: [
                            Icon(
                              Icons.person_outline,
                              size: isVerySmallScreen ? 12 : 14,
                              color: Colors.grey[500],
                            ),
                            SizedBox(width: isVerySmallScreen ? 2 : 4),
                            Expanded(
                              child: Text(
                                uploader,
                                style: TextStyle(
                                  fontSize: _getResponsiveFontSize(
                                    isVerySmallScreen ? 11 : 12,
                                    context,
                                  ),
                                  color: Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            SizedBox(width: isVerySmallScreen ? 8 : 12),
                            Icon(
                              Icons.calendar_today_outlined,
                              size: isVerySmallScreen ? 10 : 12,
                              color: Colors.grey[500],
                            ),
                            SizedBox(width: isVerySmallScreen ? 2 : 4),
                            Text(
                              _formatDate(tanggal),
                              style: TextStyle(
                                fontSize: _getResponsiveFontSize(
                                  isVerySmallScreen ? 10 : 11,
                                  context,
                                ),
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: isVerySmallScreen ? 4 : 6),

                        // Type Chip
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isVerySmallScreen ? 8 : 10,
                            vertical: isVerySmallScreen ? 2 : 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey[50],
                            borderRadius: BorderRadius.circular(
                              isVerySmallScreen ? 4 : 6,
                            ),
                          ),
                          child: Text(
                            tipe.toUpperCase(),
                            style: TextStyle(
                              fontSize: _getResponsiveFontSize(
                                isVerySmallScreen ? 10 : 11,
                                context,
                              ),
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: isVerySmallScreen ? 8 : 12),

                  /// =======================
                  /// ACTIONS MENU
                  /// =======================
                  Container(
                    width: isVerySmallScreen ? 36 : 40,
                    height: isVerySmallScreen ? 36 : 40,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(
                        isVerySmallScreen ? 8 : 10,
                      ),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: PopupMenuButton<String>(
                      icon: Icon(
                        Icons.more_vert,
                        size: isVerySmallScreen ? 18 : 20,
                        color: Colors.grey[600],
                      ),
                      padding: EdgeInsets.zero,
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'download',
                          child: Row(
                            children: [
                              Icon(
                                Icons.download,
                                size: 20,
                                color: Colors.grey[600],
                              ),
                              SizedBox(width: 8),
                              const Text('Download'),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'unenroll',
                          child: Row(
                            children: [
                              Icon(
                                Icons.exit_to_app,
                                size: 20,
                                color: Colors.red,
                              ),
                              SizedBox(width: 8),
                              const Text(
                                'Keluar',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ],
                      onSelected: (value) async {
                        if (value == 'download') {
                          final url = controller.downloadUrl(id);
                          Get.snackbar(
                            'Download',
                            'Mengunduh: $judul',
                            backgroundColor: Colors.black87,
                            colorText: Colors.white,
                          );
                        } else if (value == 'unenroll') {
                          Get.dialog(
                            AlertDialog(
                              title: const Text('Keluar dari Materi'),
                              content: const Text(
                                'Apakah Anda yakin ingin keluar dari materi ini?',
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(),
                                  child: const Text('Batal'),
                                ),
                                ElevatedButton(
                                  onPressed: () async {
                                    Get.back();
                                    await controller.unenroll(id);
                                    await _loadMyMaterials();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Keluar'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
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

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final year = date.year.toString();
      return '$day/$month/$year';
    } catch (e) {
      return dateString;
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < _verySmallScreenBreakpoint;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Materi Saya',
          style: TextStyle(
            fontSize: _getResponsiveFontSize(
              isVerySmallScreen ? 16 : 18,
              context,
            ),
            fontWeight: FontWeight.w600,
            color: Colors.black87,
            letterSpacing: isVerySmallScreen ? 0.2 : 0.3,
          ),
        ),
        centerTitle: true,
        elevation: 0.5,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        shadowColor: Colors.black.withOpacity(0.05),
        toolbarHeight: isVerySmallScreen ? 56 : kToolbarHeight,
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh_rounded,
              size: isVerySmallScreen ? 20 : 24,
              color: Colors.black54,
            ),
            onPressed: _loadMyMaterials,
            tooltip: 'Refresh',
            splashRadius: isVerySmallScreen ? 16 : 20,
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState(context)
          : _myMaterials.isEmpty
          ? _buildEmptyState(context)
          : Stack(
              children: [
                // Materials List
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    return RefreshIndicator(
                      onRefresh: () async {
                        await _loadMyMaterials();
                        return Future.delayed(
                          const Duration(milliseconds: 300),
                        );
                      },
                      color: Colors.black54,
                      backgroundColor: Colors.white,
                      displacement: isVerySmallScreen ? 30 : 40,
                      child: ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(
                          top: 16,
                          bottom: isVerySmallScreen ? 80 : 100,
                        ),
                        itemCount: _myMaterials.length,
                        itemBuilder: (context, index) {
                          return FadeTransition(
                            opacity: _fadeAnimation,
                            child: _buildMaterialCard(
                              _myMaterials[index],
                              context,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),

                // Scroll to Top Button
                if (_showScrollToTop)
                  Positioned(
                    bottom: isVerySmallScreen ? 80 : 100,
                    right: isVerySmallScreen ? 12 : 16,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          isVerySmallScreen ? 25 : 30,
                        ),
                        elevation: 2,
                        shadowColor: Colors.black.withOpacity(0.1),
                        child: InkWell(
                          onTap: _scrollToTop,
                          borderRadius: BorderRadius.circular(
                            isVerySmallScreen ? 25 : 30,
                          ),
                          child: Container(
                            width: isVerySmallScreen ? 42 : 50,
                            height: isVerySmallScreen ? 42 : 50,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                isVerySmallScreen ? 25 : 30,
                              ),
                              border: Border.all(
                                color: Colors.grey[200]!,
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.arrow_upward_rounded,
                              size: isVerySmallScreen ? 18 : 22,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                // Materials Count Badge (Optional)
                if (_myMaterials.isNotEmpty)
                  Positioned(
                    top: 16,
                    left: isVerySmallScreen ? 12 : 16,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          '${_myMaterials.length} materi',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
