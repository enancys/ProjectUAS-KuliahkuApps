import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:intl/intl.dart';
import '../controller/material_controller.dart';

class DetailMaterialPage extends StatefulWidget {
  const DetailMaterialPage({super.key});

  @override
  State<DetailMaterialPage> createState() => _DetailMaterialPageState();
}

class _DetailMaterialPageState extends State<DetailMaterialPage>
    with SingleTickerProviderStateMixin {
  final MaterialController controller = Get.find<MaterialController>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<Color?> _backgroundColorAnimation;

  late Map<String, dynamic> material;
  late int materialId;
  bool isLoading = false;
  bool isInitialized = false;
  bool _showFullDescription = false;

  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _setupScrollListener();
    _initializeFromArguments();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _backgroundColorAnimation =
        ColorTween(begin: Colors.grey.shade50, end: Colors.white).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeInOut,
          ),
        );

    _animationController.forward();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      setState(() {
        _scrollOffset = _scrollController.offset;
        _showBackToTop = _scrollController.offset > 300;
      });
    });
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOutCubic,
    );
  }

  void _initializeFromArguments() {
    final arguments = Get.arguments;

    if (arguments is int) {
      materialId = arguments;
      isLoading = true;
      _loadDetail();
    } else if (arguments is Map<String, dynamic>) {
      material = arguments;
      materialId = material['id'] as int;
      isInitialized = true;
    } else {
      Get.back();
      Get.snackbar('Error', 'Data tidak valid');
    }
  }

  Future<void> _loadDetail() async {
    try {
      final detail = await controller.fetchMaterialDetail(materialId);
      setState(() {
        material = detail;
        isLoading = false;
        isInitialized = true;
      });
    } catch (e) {
      Get.back();
      Get.snackbar('Error', 'Gagal memuat detail materi: $e');
    }
  }

  Widget _buildLoadingState() {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            flexibleSpace: FlexibleSpaceBar(
              background: Shimmer.fromColors(
                baseColor: Colors.grey.shade300,
                highlightColor: Colors.grey.shade100,
                child: Container(color: Colors.white),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 30,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Shimmer.fromColors(
                  baseColor: Colors.grey.shade300,
                  highlightColor: Colors.grey.shade100,
                  child: Container(
                    height: 100,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImage() {
    final thumbnailPath = material['thumbnail']?.toString();
    final tipe = material['tipe']?.toString().toLowerCase() ?? '';
    final fileColor = _getFileColor(tipe);
    final fileIcon = _getFileIcon(tipe);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value),
          child: Opacity(opacity: _fadeAnimation.value, child: child),
        );
      },
      child: Container(
        height: 280,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [fileColor.withOpacity(0.9), fileColor.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: fileColor.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: thumbnailPath != null && thumbnailPath.isNotEmpty
            ? _buildThumbnail(thumbnailPath)
            : _buildHeroFallback(fileColor, fileIcon, tipe),
      ),
    );
  }

  Widget _buildThumbnail(String thumbnailPath) {
    final thumbnailUrl = controller.thumbnailUrl(thumbnailPath);

    return Stack(
      children: [
        // Background blur
        Positioned.fill(
          child: Image.network(
            thumbnailUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(color: Colors.grey.shade100);
            },
          ),
        ),
        // Gradient overlay
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.transparent,
                Colors.black.withOpacity(0.1),
              ],
            ),
          ),
        ),
        // Content
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  material['tipe']?.toString().toUpperCase() ?? 'FILE',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeroFallback(Color color, IconData icon, String type) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 48),
          ),
          const SizedBox(height: 16),
          Text(
            type.isNotEmpty ? type.toUpperCase() : 'MATERI',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialInfo() {
    final judul = material['judul']?.toString() ?? 'Materi Tanpa Judul';
    final deskripsi = material['deskripsi']?.toString() ?? '';
    final tipe = material['tipe']?.toString().toUpperCase() ?? 'FILE';
    final tanggal = material['created_at']?.toString() ?? '';
    final fileSize = material['file_size']?.toString() ?? '';
    final downloadCount = material['download_count'] ?? 0;

    final fileColor = _getFileColor(tipe.toLowerCase());

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * 0.5),
          child: Opacity(opacity: _fadeAnimation.value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              judul,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
                height: 1.3,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 20),

            // Meta info row
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildMetaChip(
                  icon: Icons.calendar_today_rounded,
                  label: _formatDate(tanggal),
                  color: Colors.blue,
                ),
                if (fileSize.isNotEmpty)
                  _buildMetaChip(
                    icon: Icons.sd_storage_rounded,
                    label: fileSize,
                    color: Colors.green,
                  ),
                _buildMetaChip(
                  icon: Icons.download_rounded,
                  label: '$downloadCount downloads',
                  color: Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 24),

            // File type badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: fileColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: fileColor.withOpacity(0.2), width: 2),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getFileIcon(tipe.toLowerCase()),
                    color: fileColor,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    tipe,
                    style: TextStyle(
                      color: fileColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Description
            if (deskripsi.isNotEmpty && deskripsi != '-')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Deskripsi Materi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    deskripsi,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                    maxLines: _showFullDescription ? null : 3,
                    overflow: _showFullDescription
                        ? TextOverflow.visible
                        : TextOverflow.ellipsis,
                  ),
                  if (deskripsi.length > 150)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _showFullDescription = !_showFullDescription;
                        });
                      },
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      child: Text(
                        _showFullDescription
                            ? 'Sembunyikan'
                            : 'Baca Selengkapnya',
                        style: TextStyle(
                          color: fileColor,
                          fontWeight: FontWeight.w600,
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

  Widget _buildMetaChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploaderInfo() {
    final uploader = material['uploader']?['name']?.toString() ?? 'Anonim';
    final uploaderEmail = material['uploader']?['email']?.toString() ?? '';

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * 0.3),
          child: Opacity(opacity: _fadeAnimation.value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7E57C2), Color(0xFF5E35B1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Diunggah oleh',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    uploader,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                  ),
                  if (uploaderEmail.isNotEmpty && uploaderEmail != '-')
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        uploaderEmail,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final isEnrolled = controller.isEnrolled(materialId);
    final fileColor = _getFileColor(
      material['tipe']?.toString().toLowerCase() ?? '',
    );

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _slideAnimation.value * 0.1),
          child: Opacity(opacity: _fadeAnimation.value, child: child),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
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
        ),
        child: Column(
          children: [
            // Enroll/Unenroll button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  if (isEnrolled) {
                    await controller.unenroll(materialId);
                  } else {
                    await controller.enroll(materialId);
                  }
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEnrolled ? Colors.red.shade50 : fileColor,
                  foregroundColor: isEnrolled ? Colors.red : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: isEnrolled
                        ? BorderSide(color: Colors.red.shade200, width: 2)
                        : BorderSide.none,
                  ),
                  elevation: isEnrolled ? 0 : 4,
                  shadowColor: fileColor.withOpacity(0.3),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      isEnrolled
                          ? Icons.bookmark_remove_rounded
                          : Icons.bookmark_add_rounded,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEnrolled ? 'KELUAR MATERI' : 'DAFTAR MATERI',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Download button (only if enrolled)
            if (isEnrolled)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    final url = controller.downloadUrl(materialId);
                    Get.snackbar(
                      'Download',
                      'Mengunduh materi...',
                      backgroundColor: fileColor,
                      colorText: Colors.white,
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: fileColor,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    side: BorderSide(
                      color: fileColor.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.download_rounded, size: 24),
                      const SizedBox(width: 12),
                      const Text(
                        'DOWNLOAD MATERI',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Share button
            if (isEnrolled) const SizedBox(height: 12),
            if (isEnrolled)
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    // Implement share functionality
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.grey.shade600,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.share_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'BAGIKAN MATERI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Color _getFileColor(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFF44336);
      case 'doc':
      case 'docx':
        return const Color(0xFF2196F3);
      case 'ppt':
      case 'pptx':
        return const Color(0xFFFF9800);
      case 'video':
      case 'mp4':
        return const Color(0xFF4CAF50);
      case 'jpg':
      case 'png':
      case 'jpeg':
        return const Color(0xFF9C27B0);
      default:
        return const Color(0xFF757575);
    }
  }

  IconData _getFileIcon(String type) {
    switch (type.toLowerCase()) {
      case 'pdf':
        return Icons.picture_as_pdf_rounded;
      case 'doc':
      case 'docx':
        return Icons.description_rounded;
      case 'ppt':
      case 'pptx':
        return Icons.slideshow_rounded;
      case 'video':
      case 'mp4':
        return Icons.video_library_rounded;
      case 'jpg':
      case 'png':
      case 'jpeg':
        return Icons.image_rounded;
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inDays == 0) {
        return 'Hari ini';
      } else if (difference.inDays == 1) {
        return 'Kemarin';
      } else if (difference.inDays < 7) {
        return '${difference.inDays} hari lalu';
      } else if (difference.inDays < 30) {
        return '${(difference.inDays / 7).floor()} minggu lalu';
      } else {
        return DateFormat('dd MMM yyyy', 'id_ID').format(date);
      }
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
    if (!isInitialized) {
      return _buildLoadingState();
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            color: _backgroundColorAnimation.value,
            child: child,
          );
        },
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            // App Bar
            SliverAppBar(
              expandedHeight: 240,
              floating: false,
              pinned: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.black87,
                  ),
                  onPressed: () => Get.back(),
                  splashRadius: 20,
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: _buildHeroImage(),
              ),
            ),

            // Content
            SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 16),
                _buildMaterialInfo(),
                const SizedBox(height: 20),
                _buildUploaderInfo(),
                const SizedBox(height: 20),
                _buildActionButtons(),
                const SizedBox(height: 40),
              ]),
            ),
          ],
        ),
      ),

      // Scroll to top button
      floatingActionButton: _showBackToTop
          ? FloatingActionButton.small(
              onPressed: _scrollToTop,
              backgroundColor: Colors.white,
              foregroundColor: Colors.black87,
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.arrow_upward_rounded),
            )
          : null,
    );
  }
}
