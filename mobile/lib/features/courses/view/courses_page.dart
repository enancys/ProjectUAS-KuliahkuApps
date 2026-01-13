import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import 'package:kuliahku_app/core/widgets/app_header.dart';
import '../controller/course_controller.dart';
import 'courses_form_page.dart';

class CoursePage extends StatefulWidget {
  const CoursePage({super.key});

  @override
  State<CoursePage> createState() => _CoursePageState();
}

class _CoursePageState extends State<CoursePage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final CourseController controller = Get.find<CourseController>();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;
  double _lastScrollOffset = 0;
  bool _isScrollingDown = false;

  // Search & Filter state
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _showSearchBar = false;
  String _sortBy = 'nama';
  String _sortOrder = 'asc';

  // Filter states
  int? _filterSks;
  int? _filterSemester;
  bool _isFilterActive = false;

  // Pull to refresh
  bool _isRefreshing = false;

  // Recent delete
  Map<String, dynamic>? _recentlyDeletedCourse;
  bool _showUndoSnackbar = false;

  // Debounce timer
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initAnimations();
    _setupScrollListener();
    _setupSearchListener();
    _fetchInitialData();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Refresh data when app comes to foreground
      controller.fetchCourses();
    }
  }

  void _fetchInitialData() async {
    await Future.delayed(const Duration(milliseconds: 300));
    controller.fetchCourses();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.3, 1.0, curve: Curves.easeInOutCubic),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    // Start animations after data loads
    controller.isLoading.listen((isLoading) {
      if (!isLoading && controller.courses.isNotEmpty) {
        if (mounted) {
          _animationController.forward();
        }
      }
    });
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      final offset = _scrollController.offset;

      // Detect scroll direction
      if (offset > _lastScrollOffset + 10 && !_isScrollingDown) {
        _isScrollingDown = true;
      } else if (offset < _lastScrollOffset - 10 && _isScrollingDown) {
        _isScrollingDown = false;
      }
      _lastScrollOffset = offset;

      // Show scroll to top button
      setState(() {
        _showScrollToTop = offset > 300;
      });
    });
  }

  void _setupSearchListener() {
    _searchController.addListener(() {
      _debounceSearch();
    });
  }

  void _debounceSearch() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();

    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      if (mounted) {
        controller.filterCourses(
          searchQuery: _searchController.text,
          sortBy: _sortBy,
          sortOrder: _sortOrder,
          sks: _filterSks,
          semester: _filterSemester,
        );
        // Update filter active state
        setState(() {
          _isFilterActive =
              _searchController.text.isNotEmpty ||
              _filterSks != null ||
              _filterSemester != null ||
              _sortBy != 'nama' ||
              _sortOrder != 'asc';
        });
      }
    });
  }

  Future<void> _refreshData() async {
    setState(() => _isRefreshing = true);
    await controller.fetchCourses();
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _isRefreshing = false);
  }

  void _showBottomSheet(BuildContext context, {bool isFilter = false}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        child: DraggableScrollableSheet(
          initialChildSize: isFilter ? 0.85 : 0.7,
          minChildSize: isFilter ? 0.5 : 0.4,
          maxChildSize: 0.9,
          builder: (context, scrollController) {
            return isFilter
                ? _buildFilterSheet(scrollController)
                : _buildSortSheet(scrollController);
          },
        ),
      ),
    ).then((_) {
      // Apply filters when sheet closes
      controller.filterCourses(
        searchQuery: _searchController.text,
        sortBy: _sortBy,
        sortOrder: _sortOrder,
        sks: _filterSks,
        semester: _filterSemester,
      );
      setState(() {
        _isFilterActive =
            _searchController.text.isNotEmpty ||
            _filterSks != null ||
            _filterSemester != null ||
            _sortBy != 'nama' ||
            _sortOrder != 'asc';
      });
    });
  }

  Widget _buildSortSheet(ScrollController scrollController) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: CustomScrollView(
        controller: scrollController,
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _SheetHeaderDelegate(
              title: 'Urutkan',
              subtitle: 'Pilih cara pengurutan',
              icon: Icons.sort_rounded,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _buildSortOption('Nama Mata Kuliah', 'nama', Icons.text_fields),
                _buildSortOption('Kode Mata Kuliah', 'kode', Icons.code),
                _buildSortOption('Jumlah SKS', 'sks', Icons.school),
                _buildSortOption(
                  'Semester',
                  'semester',
                  Icons.format_list_numbered,
                ),
                const SizedBox(height: 24),
                _buildOrderToggle(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterSheet(ScrollController scrollController) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: CustomScrollView(
        controller: scrollController,
        physics: const ClampingScrollPhysics(),
        slivers: [
          SliverPersistentHeader(
            pinned: true,
            delegate: _SheetHeaderDelegate(
              title: 'Filter',
              subtitle: 'Saring berdasarkan kriteria',
              icon: Icons.filter_alt_rounded,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // SKS Filter
                _buildFilterSection(
                  title: 'Jumlah SKS',
                  icon: Icons.school,
                  children: [
                    _buildSksChip(null, 'Semua', Icons.all_inclusive),
                    _buildSksChip(1, '1 SKS', Icons.looks_one),
                    _buildSksChip(2, '2 SKS', Icons.looks_two),
                    _buildSksChip(3, '3 SKS', Icons.looks_3),
                    _buildSksChip(4, '4 SKS', Icons.looks_4),
                  ],
                ),
                const SizedBox(height: 32),

                // Semester Filter
                _buildFilterSection(
                  title: 'Semester',
                  icon: Icons.format_list_numbered,
                  children: List.generate(8, (index) {
                    final semester = index + 1;
                    return _buildSemesterChip(semester);
                  }),
                ),
                const SizedBox(height: 48),

                // Reset & Apply Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _resetFilters,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.restart_alt, size: 20),
                        label: const Text('Reset Semua'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _applyFilters();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7C3AED),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                          shadowColor: const Color(0xFF7C3AED).withOpacity(0.3),
                        ),
                        icon: const Icon(Icons.check, size: 20),
                        label: const Text('Terapkan'),
                      ),
                    ),
                  ],
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortOption(String title, String value, IconData icon) {
    final isSelected = _sortBy == value;
    return ListTile(
      onTap: () => setState(() => _sortBy = value),
      leading: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF7C3AED).withOpacity(0.1)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: isSelected ? const Color(0xFF7C3AED) : Colors.grey.shade600,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? Colors.black : Colors.grey.shade700,
        ),
      ),
      trailing: isSelected
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _sortOrder == 'asc'
                        ? Icons.arrow_upward
                        : Icons.arrow_downward,
                    size: 14,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _sortOrder == 'asc' ? 'A-Z' : 'Z-A',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildOrderToggle() {
    return Card(
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.swap_vert, color: Colors.grey.shade600, size: 20),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Urutan',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
            ToggleButtons(
              isSelected: [_sortOrder == 'asc', _sortOrder == 'desc'],
              onPressed: (index) {
                setState(() {
                  _sortOrder = index == 0 ? 'asc' : 'desc';
                });
              },
              borderRadius: BorderRadius.circular(12),
              selectedColor: const Color(0xFF7C3AED),
              fillColor: const Color(0xFF7C3AED).withOpacity(0.1),
              constraints: const BoxConstraints(minHeight: 40, minWidth: 80),
              children: const [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_upward, size: 16),
                      SizedBox(width: 6),
                      Text('Naik'),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Icon(Icons.arrow_downward, size: 16),
                      SizedBox(width: 6),
                      Text('Turun'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFF7C3AED)),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: children),
      ],
    );
  }

  Widget _buildSksChip(int? value, String label, IconData icon) {
    final isSelected = _filterSks == value;
    return ChoiceChip.elevated(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16), const SizedBox(width: 6), Text(label)],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _filterSks = selected ? value : null);
      },
      selectedColor: const Color(0xFF7C3AED),
      backgroundColor: Colors.white,
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.grey.shade300,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey.shade700,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildSemesterChip(int semester) {
    final isSelected = _filterSemester == semester;
    return ChoiceChip.elevated(
      label: Text('Semester $semester'),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _filterSemester = selected ? semester : null);
      },
      selectedColor: const Color(0xFF7C3AED),
      backgroundColor: Colors.white,
      elevation: isSelected ? 2 : 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.grey.shade300,
          width: isSelected ? 1.5 : 1,
        ),
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.grey.shade700,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _filterSks = null;
      _filterSemester = null;
      _sortBy = 'nama';
      _sortOrder = 'asc';
      _searchController.clear();
      _isFilterActive = false;
    });
    controller.filterCourses();
  }

  void _applyFilters() {
    controller.filterCourses(
      searchQuery: _searchController.text,
      sortBy: _sortBy,
      sortOrder: _sortOrder,
      sks: _filterSks,
      semester: _filterSemester,
    );
    setState(() {
      _isFilterActive =
          _searchController.text.isNotEmpty ||
          _filterSks != null ||
          _filterSemester != null ||
          _sortBy != 'nama' ||
          _sortOrder != 'asc';
    });
  }

  Widget _buildSearchBar() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      switchInCurve: Curves.easeInOutCubic,
      switchOutCurve: Curves.easeInOutCubic,
      child: _showSearchBar
          ? Padding(
              key: const ValueKey('search-bar'),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Material(
                elevation: 4,
                borderRadius: BorderRadius.circular(20),
                shadowColor: Colors.black.withOpacity(0.1),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Cari mata kuliah...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: Colors.grey.shade600,
                    ),
                    suffixIcon: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: _searchController.text.isNotEmpty
                          ? IconButton(
                              key: const ValueKey('clear-button'),
                              icon: Icon(
                                Icons.close_rounded,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                _searchFocusNode.unfocus();
                              },
                            )
                          : IconButton(
                              key: const ValueKey('close-button'),
                              icon: Icon(
                                Icons.arrow_back_rounded,
                                color: Colors.grey.shade600,
                              ),
                              onPressed: () {
                                setState(() => _showSearchBar = false);
                                _searchFocusNode.unfocus();
                              },
                            ),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 20,
                    ),
                  ),
                  style: const TextStyle(fontSize: 16),
                  textInputAction: TextInputAction.search,
                ),
              ),
            )
          : const SizedBox(key: ValueKey('empty-search')),
    );
  }

  Widget _buildFloatingActionButton() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      margin: EdgeInsets.only(bottom: _showSearchBar ? 80 : 16),
      child: FloatingActionButton.extended(
        onPressed: () => Get.off(() => CourseFormPage()),
        backgroundColor: const Color(0xFF7C3AED),
        foregroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Tambah',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildScrollToTopButton() {
    return AnimatedSlide(
      duration: const Duration(milliseconds: 300),
      offset: _showScrollToTop ? Offset.zero : const Offset(0, 2),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _showScrollToTop ? 1 : 0,
        child: Container(
          margin: const EdgeInsets.only(bottom: 80),
          child: FloatingActionButton.small(
            onPressed: () {
              _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeInOutCubic,
              );
            },
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF7C3AED),
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.arrow_upward_rounded),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Lottie.asset(
                'assets/animations/empty.json',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 24),
              Text(
                _searchController.text.isEmpty
                    ? 'Belum Ada Mata Kuliah'
                    : 'Tidak Ditemukan',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _searchController.text.isEmpty
                    ? 'Mulai dengan menambahkan mata kuliah pertama Anda'
                    : 'Coba gunakan kata kunci lain atau hapus filter',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () => Get.off(() => CourseFormPage()),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: const Color(0xFF7C3AED).withOpacity(0.3),
                ),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  _searchController.text.isEmpty
                      ? 'Tambah Mata Kuliah'
                      : 'Tambah Baru',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: 6,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          child: Shimmer.fromColors(
            baseColor: Colors.grey.shade200,
            highlightColor: Colors.grey.shade100,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course, int index) {
    final courseName = course['nama_mk']?.toString() ?? 'Tidak ada nama';
    final courseCode = course['kode_mk']?.toString() ?? '-';
    final sks = course['sks'] ?? 0;
    final semester = course['semester'] ?? '-';

    // Color based on semester
    final semesterColors = [
      const Color(0xFFEF4444), // 1
      const Color(0xFFF59E0B), // 2
      const Color(0xFF10B981), // 3
      const Color(0xFF3B82F6), // 4
      const Color(0xFF8B5CF6), // 5
      const Color(0xFFEC4899), // 6
      const Color(0xFF14B8A6), // 7
      const Color(0xFFF97316), // 8
    ];
    final semesterIndex = (semester is int ? semester - 1 : 0).clamp(0, 7);
    final semesterColor = semesterColors[semesterIndex];

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              elevation: 2,
              shadowColor: Colors.black.withOpacity(0.05),
              child: InkWell(
                onTap: () => Get.off(() => CourseFormPage(courseData: course)),
                borderRadius: BorderRadius.circular(24),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      // Semester Badge
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              semesterColor.withOpacity(0.2),
                              semesterColor.withOpacity(0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              semester.toString(),
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: semesterColor,
                                height: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'SMT',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: semesterColor.withOpacity(0.8),
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),

                      // Course Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Course Name and Code
                            Text(
                              courseName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: Colors.black87,
                                height: 1.3,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  Icons.code_rounded,
                                  size: 14,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  courseCode,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: semesterColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.school_rounded,
                                        size: 14,
                                        color: semesterColor,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$sks SKS',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                          color: semesterColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Action Buttons
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => Get.off(
                                      () => CourseFormPage(courseData: course),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      side: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.edit_rounded,
                                      size: 16,
                                      color: Colors.grey.shade700,
                                    ),
                                    label: const Text('Edit'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () => _showDeleteDialog(course),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      side: BorderSide(
                                        color: Colors.red.shade300,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: Icon(
                                      Icons.delete_rounded,
                                      size: 16,
                                      color: Colors.red.shade600,
                                    ),
                                    label: Text(
                                      'Hapus',
                                      style: TextStyle(
                                        color: Colors.red.shade600,
                                      ),
                                    ),
                                  ),
                                ),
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
        ),
      ),
    );
  }

  void _showDeleteDialog(Map<String, dynamic> course) {
    _recentlyDeletedCourse = course;

    Get.dialog(
      AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.delete_forever_rounded,
                size: 36,
                color: Colors.red.shade600,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Hapus Mata Kuliah?',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              course['nama_mk']?.toString() ?? 'Mata kuliah ini',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.grey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Data yang telah dihapus akan hilang permanen',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey, height: 1.4),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Get.back();
                      controller.deleteCourse(course['id']);
                      _showUndoSnackbar = true;

                      // Show undo snackbar
                      Get.showSnackbar(
                        GetSnackBar(
                          message: 'Mata kuliah berhasil dihapus',
                          duration: const Duration(seconds: 4),
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.black87,
                          borderRadius: 20,
                          margin: const EdgeInsets.all(24),
                          padding: const EdgeInsets.all(20),
                          icon: const Icon(
                            Icons.check_circle,
                            color: Colors.white,
                          ),
                          shouldIconPulse: true,
                          mainButton: TextButton(
                            onPressed: () {
                              if (_recentlyDeletedCourse != null) {
                                // TODO: Implement undo delete
                                Get.closeCurrentSnackbar();
                              }
                            },
                            child: const Text(
                              'BATAL',
                              style: TextStyle(
                                color: Color(0xFF7C3AED),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Hapus',
                      style: TextStyle(fontWeight: FontWeight.w600),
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

  List<Widget> _buildAppBarActions() {
    return [
      // Search Button
      IconButton(
        icon: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.search_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        onPressed: () {
          setState(() => _showSearchBar = true);
          _searchFocusNode.requestFocus();
        },
      ),

      // Filter Button
      IconButton(
        icon: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Badge(
            isLabelVisible: _isFilterActive,
            backgroundColor: Colors.red,
            smallSize: 8,
            offset: const Offset(2, -2),
            child: const Icon(
              Icons.filter_alt_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
        onPressed: () => _showBottomSheet(context, isFilter: true),
      ),
    ];
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounceTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppHeader(
        title: 'Mata Kuliah',
        subtitle: 'Daftar mata kuliah Anda', // Default subtitle
        icon: Icons.school_rounded,
        actions: _buildAppBarActions(),
        iconColor: Colors.white,
        titleColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF7C3AED).withOpacity(0.05),
              Colors.transparent,
            ],
            stops: const [0, 0.3],
          ),
        ),
        child: Obx(() {
          // Update subtitle based on data
          final total = controller.courses.length;
          final filtered = controller.filteredCourses.length;
          final subtitleText = filtered == total
              ? '$total mata kuliah'
              : '$filtered dari $total mata kuliah';

          return Stack(
            children: [
              // Main Content
              RefreshIndicator(
                onRefresh: _refreshData,
                color: const Color(0xFF7C3AED),
                backgroundColor: Colors.white,
                child: CustomScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Search Bar
                    SliverToBoxAdapter(
                      child: AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        child: _buildSearchBar(),
                      ),
                    ),

                    // Filter Info
                    if (_searchController.text.isNotEmpty ||
                        _filterSks != null ||
                        _filterSemester != null ||
                        _sortBy != 'nama' ||
                        _sortOrder != 'asc')
                      SliverToBoxAdapter(
                        child: Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.filter_alt_rounded,
                                size: 16,
                                color: const Color(0xFF7C3AED),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _getFilterInfoText(),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton(
                                onPressed: _resetFilters,
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  minimumSize: const Size(0, 0),
                                ),
                                child: const Text(
                                  'Reset',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Content
                    SliverPadding(
                      padding: const EdgeInsets.only(top: 8, bottom: 100),
                      sliver: controller.isLoading.value
                          ? SliverToBoxAdapter(child: _buildLoadingState())
                          : controller.filteredCourses.isEmpty
                          ? SliverFillRemaining(child: _buildEmptyState())
                          : SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                return _buildCourseCard(
                                  controller.filteredCourses[index],
                                  index,
                                );
                              }, childCount: controller.filteredCourses.length),
                            ),
                    ),
                  ],
                ),
              ),

              // Floating Action Button
              Positioned(
                right: 24,
                bottom: 0,
                child: Column(
                  children: [
                    _buildScrollToTopButton(),
                    _buildFloatingActionButton(),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  String _getFilterInfoText() {
    final total = controller.courses.length;
    final filtered = controller.filteredCourses.length;
    final hasSearch = _searchController.text.isNotEmpty;
    final hasFilter = _filterSks != null || _filterSemester != null;
    final hasCustomSort = !(_sortBy == 'nama' && _sortOrder == 'asc');

    String text = 'Menampilkan $filtered dari $total mata kuliah';
    if (hasSearch) {
      text += ' untuk "${_searchController.text}"';
    }
    if (hasFilter || hasCustomSort) {
      text += ' (dengan filter)';
    }

    return text;
  }
}

class _SheetHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final String subtitle;
  final IconData icon;

  _SheetHeaderDelegate({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF7C3AED).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, color: const Color(0xFF7C3AED), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 20),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 140;

  @override
  double get minExtent => 140;

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return true;
  }
}
