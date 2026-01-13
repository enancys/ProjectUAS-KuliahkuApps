import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/core/config/app_routes.dart';
import 'package:kuliahku_app/core/widgets/app_header.dart';
import 'package:shimmer/shimmer.dart';
import 'package:badges/badges.dart' as badges;
import '../controller/material_controller.dart';

class MaterialsPage extends StatefulWidget {
  const MaterialsPage({super.key});

  @override
  State<MaterialsPage> createState() => _MaterialsPageState();
}

class _MaterialsPageState extends State<MaterialsPage>
    with SingleTickerProviderStateMixin {
  final MaterialController controller = Get.find<MaterialController>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  bool _showSearchBar = false;
  String _selectedFilter = 'Semua';
  final List<String> _filters = ['Semua', 'PDF', 'DOC', 'PPT', 'VIDEO'];

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _setupScrollListener();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchMaterials();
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
        curve: const Interval(0.0, 0.7, curve: Curves.easeInOutCubic),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeOutBack),
      ),
    );
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.offset > 100 && !_showSearchBar) {
        setState(() => _showSearchBar = true);
      }
    });
  }

  Widget _buildSearchBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      height: _showSearchBar ? 56 : 0,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: _showSearchBar
          ? TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _searchQuery = value),
              decoration: InputDecoration(
                hintText: 'Cari materi...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.deepPurple.shade500,
                ),
                suffixIcon: IconButton(
                  icon: Icon(Icons.close_rounded, color: Colors.grey.shade500),
                  onPressed: () {
                    setState(() {
                      _showSearchBar = false;
                      _searchController.clear();
                      _searchQuery = '';
                    });
                  },
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
              style: const TextStyle(fontSize: 16),
            )
          : const SizedBox(),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 42,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return GestureDetector(
            onTap: () => setState(() => _selectedFilter = filter),
            child: Container(
              margin: EdgeInsets.only(right: 8, left: index == 0 ? 0 : 0),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.deepPurple : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
                border: isSelected
                    ? null
                    : Border.all(color: Colors.grey.shade300, width: 1),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                filter,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey.shade700,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredMaterials {
    return controller.materials.where((material) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final judul = material['judul']?.toString().toLowerCase() ?? '';
        final uploader =
            material['uploader']?['name']?.toString().toLowerCase() ?? '';
        final tipe = material['tipe']?.toString().toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();

        if (!judul.contains(query) &&
            !uploader.contains(query) &&
            !tipe.contains(query)) {
          return false;
        }
      }

      // Type filter
      if (_selectedFilter != 'Semua') {
        if (material['tipe']?.toUpperCase() != _selectedFilter) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.deepPurple.withOpacity(0.1),
                    Colors.purple.withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _searchQuery.isNotEmpty || _selectedFilter != 'Semua'
                    ? Icons.search_off_rounded
                    : Icons.library_books_rounded,
                size: 64,
                color: Colors.deepPurple.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _searchQuery.isNotEmpty || _selectedFilter != 'Semua'
                  ? 'Materi tidak ditemukan'
                  : 'Belum ada materi',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _searchQuery.isNotEmpty || _selectedFilter != 'Semua'
                    ? 'Coba ubah kata kunci pencarian atau filter tipe'
                    : 'Tunggu sampai dosen mengunggah materi pertama',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (_searchQuery.isNotEmpty || _selectedFilter != 'Semua')
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _selectedFilter = 'Semua';
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text('Reset Filter'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: 4,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade200,
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 20,
                        width: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 16,
                        width: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 30,
                        width: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getFileTypeColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'pdf':
        return const Color(0xFFF44336); // Red
      case 'doc':
      case 'docx':
        return const Color(0xFF2196F3); // Blue
      case 'ppt':
      case 'pptx':
        return const Color(0xFFFF9800); // Orange
      case 'video':
      case 'mp4':
        return const Color(0xFF4CAF50); // Green
      default:
        return const Color(0xFF9C27B0); // Purple
    }
  }

  IconData _getFileTypeIcon(String? type) {
    switch (type?.toLowerCase()) {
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
      default:
        return Icons.insert_drive_file_rounded;
    }
  }

  Widget _buildMaterialCard(Map<String, dynamic> material, int index) {
    final id = material['id'];
    final judul = material['judul'] ?? 'Materi Tanpa Judul';
    final uploader = material['uploader']?['name'] ?? 'Anonim';
    final tipe = material['tipe']?.toUpperCase() ?? 'FILE';
    final createdAt = material['created_at'] ?? '';
    final fileSize = material['file_size'] ?? '';
    final downloadCount = material['download_count'] ?? 0;

    final fileColor = _getFileTypeColor(material['tipe']);
    final fileIcon = _getFileTypeIcon(material['tipe']);

    return GestureDetector(
      behavior: HitTestBehavior.opaque, // ← TAMBAHKAN INI
      onTap: () {
        print('Card tapped: $judul');
        Get.toNamed(AppRoutes.materialDetail, arguments: material);
      },
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, 50 * (1 - _fadeAnimation.value)),
            child: Opacity(
              opacity: _fadeAnimation.value * (1 - (index * 0.05)),
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: child,
              ),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.grey.shade100, width: 1),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade50,
                    blurRadius: 15,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: fileColor.withOpacity(0.05),
                    blurRadius: 20,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // File Type Badge
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          fileColor.withOpacity(0.9),
                          fileColor.withOpacity(0.7),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: fileColor.withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Icon(fileIcon, color: Colors.white, size: 32),
                    ),
                  ),

                  const SizedBox(width: 16),

                  // Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                judul,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // Bookmark Button dengan GestureDetector
                            GestureDetector(
                              onTap: () {
                                final isEnrolled = controller.isEnrolled(id);
                                if (isEnrolled) {
                                  controller.unenroll(id);
                                } else {
                                  controller.enroll(id);
                                }
                              },
                              child: Obx(() {
                                final isEnrolled = controller.isEnrolled(id);
                                return badges.Badge(
                                  badgeStyle: badges.BadgeStyle(
                                    badgeColor: isEnrolled
                                        ? Colors.green
                                        : Colors.deepPurple,
                                  ),
                                  badgeContent: Text(
                                    isEnrolled ? '✓' : '+',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  child: Icon(
                                    isEnrolled
                                        ? Icons.bookmark_rounded
                                        : Icons.bookmark_border_rounded,
                                    color: isEnrolled
                                        ? Colors.green
                                        : Colors.grey.shade500,
                                    size: 24,
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Uploader & Date
                        Row(
                          children: [
                            Icon(
                              Icons.person_rounded,
                              size: 14,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                uploader,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (createdAt.isNotEmpty) ...[
                              const SizedBox(width: 12),
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: Colors.grey.shade500,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _formatDate(createdAt),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ],
                        ),

                        const SizedBox(height: 16),

                        // File Info & Actions
                        Row(
                          children: [
                            // File Type Tag
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: fileColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: fileColor.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                tipe,
                                style: TextStyle(
                                  color: fileColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            // File Size
                            if (fileSize.isNotEmpty)
                              Row(
                                children: [
                                  Icon(
                                    Icons.sd_storage_rounded,
                                    size: 14,
                                    color: Colors.grey.shade500,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    fileSize,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),

                            const Spacer(),

                            // Download Count
                            Row(
                              children: [
                                Icon(
                                  Icons.download_rounded,
                                  size: 14,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '$downloadCount',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(width: 12),

                            // Action Menu dengan IgnorePointer
                            _buildActionMenu(id),
                          ],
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

  // Method terpisah untuk Action Menu
  Widget _buildActionMenu(int materialId) {
    return IgnorePointer(
      ignoring: false, // Masih bisa diklik untuk menu
      child: GestureDetector(
        onTapDown: (_) {}, // Kosongkan agar tidak mengganggu
        child: PopupMenuButton<String>(
          icon: Icon(Icons.more_vert_rounded, color: Colors.grey.shade600),
          onSelected: (value) {
            print('Menu selected: $value');
            if (value == 'download') {
              final url = controller.downloadUrl(materialId);
              Get.snackbar(
                'Download',
                'Mengunduh materi...',
                backgroundColor: Colors.deepPurple,
                colorText: Colors.white,
              );
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'detail',
              child: Row(
                children: [
                  Icon(Icons.info_outline_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Detail'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'download',
              child: Row(
                children: [
                  Icon(Icons.download_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Download'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: Row(
                children: [
                  Icon(Icons.share_rounded, size: 20),
                  SizedBox(width: 8),
                  Text('Bagikan'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }

  List<Widget> _buildAppBarActions() {
    return [
      // My Materials Button
      badges.Badge(
        position: badges.BadgePosition.topEnd(top: -8, end: -8),
        badgeContent: Obx(() {
          final enrolledCount = controller.enrolledMaterials.length;
          return Text(
            enrolledCount > 9 ? '9+' : '$enrolledCount',
            style: const TextStyle(fontSize: 10, color: Colors.white),
          );
        }),
        badgeStyle: const badges.BadgeStyle(badgeColor: Colors.deepPurple),
        child: IconButton(
          icon: const Icon(
            Icons.bookmark_rounded,
            color: Colors.white,
            size: 24,
          ),
          tooltip: 'Materi Saya',
          onPressed: () {
            Get.offNamed(AppRoutes.myMaterials);
          },
        ),
      ),

      // Refresh Button
      IconButton(
        icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
        onPressed: controller.fetchMaterials,
        tooltip: 'Refresh',
      ),
    ];
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      appBar: AppHeader(
        title: 'Bank Materi',
        subtitle: 'Koleksi materi pembelajaran',
        icon: Icons.library_books_rounded,
        actions: _buildAppBarActions(),
        titleColor: Colors.white,
        iconColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return _buildLoadingState();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (controller.materials.isNotEmpty &&
              _animationController.status != AnimationStatus.completed) {
            _animationController.forward();
          }
        });

        return Column(
          children: [
            // Search Bar
            _buildSearchBar(),

            const SizedBox(height: 12),

            // Filter Chips
            _buildFilterChips(),

            const SizedBox(height: 12),

            // Materials Count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  Text(
                    '${_filteredMaterials.length} Materi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const Spacer(),
                  Obx(() {
                    final enrolledCount = controller.enrolledMaterials.length;
                    return Text(
                      '$enrolledCount terdaftar',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Materials List
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await controller.fetchMaterials();
                  return Future.delayed(const Duration(milliseconds: 300));
                },
                color: Colors.deepPurple,
                backgroundColor: Colors.white,
                child: _filteredMaterials.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        controller: _scrollController,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: _filteredMaterials.length,
                        itemBuilder: (context, index) {
                          return _buildMaterialCard(
                            _filteredMaterials[index],
                            index,
                          );
                        },
                      ),
              ),
            ),
          ],
        );
      }),

      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Get.toNamed(AppRoutes.addMaterial);
        },
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Upload Materi',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
