import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:kuliahku_app/core/widgets/app_header.dart'; // Import AppHeader
import '../controller/schedule_controller.dart';
import '../../courses/controller/course_controller.dart';
import 'schedule_form_page.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final ScheduleController _controller = Get.find<ScheduleController>();
  late CourseController _courseController;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  String? _selectedDay;
  int _currentPage = 0;
  final int _itemsPerPage = 8;

  final List<String> _days = [
    'Semua',
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  @override
  void initState() {
    super.initState();

    // Initialize CourseController properly
    if (Get.isRegistered<CourseController>()) {
      _courseController = Get.find<CourseController>();
    } else {
      _courseController = Get.put(CourseController());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.fetchSchedules();
      _courseController.fetchCourses();
    });
  }

  List<Map<String, dynamic>> get _filteredSchedules {
    return _controller.schedules.where((schedule) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final course = schedule['course'] ?? {};
        final courseName = course['nama_mk']?.toString().toLowerCase() ?? '';
        final courseCode = course['kode_mk']?.toString().toLowerCase() ?? '';
        final room = schedule['ruangan']?.toString().toLowerCase() ?? '';
        final dosen = course['dosen']?.toString().toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();

        if (!courseName.contains(query) &&
            !courseCode.contains(query) &&
            !room.contains(query) &&
            !dosen.contains(query)) {
          return false;
        }
      }

      // Day filter
      if (_selectedDay != null && _selectedDay != 'Semua') {
        if (schedule['hari']?.toString() != _selectedDay) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<Map<String, dynamic>> get _paginatedSchedules {
    final start = _currentPage * _itemsPerPage;
    final end = (start + _itemsPerPage).clamp(0, _filteredSchedules.length);
    return start >= _filteredSchedules.length
        ? []
        : _filteredSchedules.sublist(start, end);
  }

  int get _totalPages => (_filteredSchedules.length / _itemsPerPage).ceil();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Method untuk build AppBar actions
  List<Widget> _buildAppBarActions() {
    return [
      // Refresh Button
      IconButton(
        icon: const Icon(Icons.refresh_rounded, color: Colors.white, size: 24),
        onPressed: () {
          _controller.fetchSchedules();
          _courseController.fetchCourses();
        },
        tooltip: 'Refresh',
      ),
    ];
  }

  Widget _buildSearchFilter() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Column(
        children: [
          // Search Bar
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                  _currentPage = 0;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari mata kuliah, dosen, ruangan...',
                hintStyle: TextStyle(color: Colors.grey.shade500),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.deepPurple,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.clear_rounded,
                          color: Colors.grey.shade500,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Day Filter Chips
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              itemBuilder: (context, index) {
                final day = _days[index];
                final isSelected =
                    _selectedDay == day ||
                    (_selectedDay == null && day == 'Semua');

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedDay = day == 'Semua' ? null : day;
                      _currentPage = 0;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(right: 8, left: index == 0 ? 0 : 0),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.deepPurple : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? Colors.deepPurple
                            : Colors.grey.shade300,
                        width: isSelected ? 0 : 1,
                      ),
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
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : Colors.grey.shade700,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoading() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      itemCount: 3,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          height: 160,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Skeleton for time badge
                Container(
                  width: 120,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 16),
                // Skeleton for course name
                Container(
                  width: double.infinity,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: 180,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 36,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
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
                _searchQuery.isNotEmpty || _selectedDay != null
                    ? Icons.search_off_rounded
                    : Icons.schedule_rounded,
                size: 64,
                color: Colors.deepPurple.withOpacity(0.4),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _searchQuery.isNotEmpty || _selectedDay != null
                  ? 'Tidak ada jadwal ditemukan'
                  : 'Belum ada jadwal',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                _searchQuery.isNotEmpty || _selectedDay != null
                    ? 'Coba ubah kata kunci pencarian atau filter hari'
                    : 'Tambahkan jadwal kuliah pertama Anda',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey.shade600,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 32),
            if (_searchQuery.isNotEmpty || _selectedDay != null)
              ElevatedButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchQuery = '';
                    _selectedDay = null;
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

  Widget _buildScheduleList() {
    return RefreshIndicator.adaptive(
      onRefresh: () async {
        await _controller.fetchSchedules();
        await _courseController.fetchCourses();
      },
      color: Colors.deepPurple,
      backgroundColor: Colors.white,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        itemCount: _paginatedSchedules.length,
        itemBuilder: (context, index) {
          return _buildScheduleCard(_paginatedSchedules[index], index);
        },
      ),
    );
  }

  Widget _buildScheduleCard(Map<String, dynamic> schedule, int index) {
    final day = schedule['hari']?.toString() ?? '-';
    final startTime = schedule['jam_mulai']?.toString() ?? '-';
    final endTime = schedule['jam_selesai']?.toString() ?? '-';
    final room = schedule['ruangan']?.toString() ?? '-';
    final course = schedule['course'] ?? {};
    final courseName = course['nama_mk']?.toString() ?? '-';
    final courseCode = course['kode_mk']?.toString() ?? '';
    final dosen = course['dosen']?.toString() ?? '';
    final dayColor = _getDayColor(day);

    return AnimatedContainer(
      duration: Duration(milliseconds: 200 + (index * 50)),
      margin: const EdgeInsets.only(bottom: 12),
      transform: Matrix4.identity()..translate(0.0, index == 0 ? 0.0 : 0.0),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        elevation: 2,
        shadowColor: Colors.black.withOpacity(0.05),
        child: InkWell(
          onTap: () => Get.to(() => ScheduleFormPage(scheduleData: schedule)),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.grey.shade100, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Time and Day
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Time Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            dayColor.withOpacity(0.9),
                            dayColor.withOpacity(0.7),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: dayColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '$startTime - $endTime',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Day Tag
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: dayColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: dayColor.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        day.toUpperCase(),
                        style: TextStyle(
                          color: dayColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Course Info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      courseName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    if (courseCode.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.shade50,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.blueGrey.shade100),
                        ),
                        child: Text(
                          courseCode,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.blueGrey.shade700,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: 24),

                // Details Row
                Row(
                  children: [
                    // Room
                    Expanded(
                      flex: 2,
                      child: _buildDetailItem(
                        icon: Icons.location_on_outlined,
                        text: room,
                        color: Colors.blue.shade50,
                        iconColor: Colors.blue.shade700,
                      ),
                    ),

                    const SizedBox(width: 12),

                    // Lecturer
                    if (dosen.isNotEmpty && dosen != '-')
                      Expanded(
                        flex: 3,
                        child: _buildDetailItem(
                          icon: Icons.person_outline,
                          text: dosen,
                          color: Colors.green.shade50,
                          iconColor: Colors.green.shade700,
                        ),
                      ),

                    const SizedBox(width: 12),

                    // Edit Button
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () => Get.to(
                          () => ScheduleFormPage(scheduleData: schedule),
                        ),
                        icon: Icon(
                          Icons.edit_rounded,
                          color: Colors.grey.shade700,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        splashRadius: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String text,
    required Color color,
    required Color iconColor,
  }) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade800,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous Button
          ElevatedButton(
            onPressed: _currentPage > 0
                ? () => setState(() => _currentPage--)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey.shade50,
              foregroundColor: Colors.grey.shade700,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              disabledBackgroundColor: Colors.grey.shade100,
              disabledForegroundColor: Colors.grey.shade400,
            ),
            child: const Row(
              children: [
                Icon(Icons.chevron_left, size: 20),
                SizedBox(width: 8),
                Text('Sebelumnya'),
              ],
            ),
          ),

          // Page Info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.deepPurple.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${_currentPage + 1} / $_totalPages',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.deepPurple,
                fontSize: 14,
              ),
            ),
          ),

          // Next Button
          ElevatedButton(
            onPressed: _currentPage < _totalPages - 1
                ? () => setState(() => _currentPage++)
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepPurple,
              foregroundColor: Colors.white,
              elevation: 2,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              disabledBackgroundColor: Colors.grey.shade100,
              disabledForegroundColor: Colors.grey.shade400,
            ),
            child: const Row(
              children: [
                Text('Selanjutnya'),
                SizedBox(width: 8),
                Icon(Icons.chevron_right, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getDayColor(String day) {
    switch (day.toLowerCase()) {
      case 'senin':
        return const Color(0xFF4CAF50); // Green
      case 'selasa':
        return const Color(0xFF2196F3); // Blue
      case 'rabu':
        return const Color(0xFFFF9800); // Orange
      case 'kamis':
        return const Color(0xFF9C27B0); // Purple
      case 'jumat':
        return const Color(0xFFF44336); // Red
      case 'sabtu':
        return const Color(0xFF795548); // Brown
      case 'minggu':
        return const Color(0xFF607D8B); // Blue Grey
      default:
        return const Color(0xFF757575); // Grey
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50,
      appBar: AppHeader(
        title: 'Jadwal Kuliah',
        subtitle: 'Daftar jadwal kuliah Anda',
        icon: Icons.schedule_rounded,
        actions: _buildAppBarActions(),
        titleColor: Colors.white,
        iconColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Search & Filter
            _buildSearchFilter(),

            // Content
            Expanded(
              child: Obx(() {
                if (_controller.isLoading.value) {
                  return _buildLoading();
                }

                if (_filteredSchedules.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildScheduleList();
              }),
            ),

            // Pagination
            if (_filteredSchedules.length > _itemsPerPage) _buildPagination(),
          ],
        ),
      ),

      // FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const ScheduleFormPage()),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text(
          'Jadwal Baru',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
