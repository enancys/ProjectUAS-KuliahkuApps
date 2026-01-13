import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/tasks_controller.dart';
import '../../courses/controller/course_controller.dart';

class TaskFormPage extends StatefulWidget {
  final Map<String, dynamic>? taskData;

  const TaskFormPage({super.key, this.taskData});

  @override
  State<TaskFormPage> createState() => _TaskFormPageState();
}

class _TaskFormPageState extends State<TaskFormPage>
    with SingleTickerProviderStateMixin {
  final TaskController taskController = Get.find<TaskController>();
  final CourseController courseController = Get.find<CourseController>();

  final _formKey = GlobalKey<FormState>();

  int? selectedCourseId;
  final judulController = TextEditingController();
  final deskripsiController = TextEditingController();
  final deadlineController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideUpAnimation;
  late Animation<Color?> _buttonColorAnimation;

  String selectedPriority = 'sedang';
  List<String> priorities = ['tinggi', 'sedang', 'rendah'];

  bool get isEdit => widget.taskData != null;

  static const double _smallScreenBreakpoint = 600;
  static const double _verySmallScreenBreakpoint = 400;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initializeForm();

    if (courseController.courses.isEmpty) {
      courseController.fetchCourses();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
      ),
    );

    _slideUpAnimation = Tween<double>(begin: 40.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutBack),
      ),
    );

    _buttonColorAnimation =
        ColorTween(
          begin: Colors.grey[300],
          end: const Color(0xFF007AFF),
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.5, 1.0, curve: Curves.easeInOut),
          ),
        );
  }

  void _initializeForm() {
    final data = widget.taskData;
    if (data != null) {
      selectedCourseId = data['course_id'];
      judulController.text = data['judul']?.toString() ?? '';
      deskripsiController.text = data['deskripsi']?.toString() ?? '';
      deadlineController.text = data['deadline']?.toString() ?? '';
      selectedPriority = data['priority']?.toString() ?? 'sedang';
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'tinggi':
        return const Color(0xFFFF3B30); // iOS Red
      case 'sedang':
        return const Color(0xFFFF9500); // iOS Orange
      case 'rendah':
        return const Color(0xFF34C759); // iOS Green
      default:
        return const Color(0xFF8E8E93); // iOS Gray
    }
  }

  Future<void> _selectDeadline() async {
    final initialDate = deadlineController.text.isNotEmpty
        ? DateTime.tryParse(deadlineController.text) ?? DateTime.now()
        : DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(DateTime.now().year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF007AFF),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            dialogTheme: DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        deadlineController.text = picked.toIso8601String().split('T').first;
      });
    }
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

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCourseId == null) {
      Get.snackbar(
        'Peringatan',
        'Pilih mata kuliah terlebih dahulu',
        backgroundColor: const Color(0xFFFF9500),
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        borderRadius: 12,
      );
      return;
    }

    final data = {
      'course_id': selectedCourseId,
      'judul': judulController.text.trim(),
      'deskripsi': deskripsiController.text.trim(),
      'deadline': deadlineController.text,
      'priority': selectedPriority,
    };

    if (isEdit) {
      taskController.updateTask(widget.taskData!['id'], data);
      Get.snackbar(
        'Berhasil',
        'Tugas berhasil diperbarui',
        backgroundColor: const Color(0xFF34C759),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      Get.back();
    } else {
      taskController.addTask(data);
      Get.snackbar(
        'Berhasil',
        'Tugas berhasil ditambahkan',
        backgroundColor: const Color(0xFF34C759),
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
      Get.back();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    judulController.dispose();
    deskripsiController.dispose();
    deadlineController.dispose();
    super.dispose();
  }

  Widget _buildFormField({
    required String label,
    required String hintText,
    required IconData icon,
    required Widget child,
    required Animation<double> animation,
    String? description,
  }) {
    return Transform.translate(
      offset: Offset(0, _slideUpAnimation.value),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
            if (description != null) ...[
              const SizedBox(height: 4),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
            const SizedBox(height: 12),
            child,
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
    int? maxLines = 1,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        readOnly: readOnly,
        onTap: onTap,
        maxLines: maxLines,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          fontWeight: FontWeight.w400,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.grey[500],
            fontWeight: FontWeight.w400,
          ),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFF007AFF), width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
          contentPadding: EdgeInsets.symmetric(
            vertical: maxLines == 1 ? 16 : 12,
            horizontal: 16,
          ),
          suffixIcon: suffixIcon,
        ),
        validator: validator,
      ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF007AFF)),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Memuat data mata kuliah...',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(15, context),
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Mohon tunggu sebentar',
            style: TextStyle(
              fontSize: _getResponsiveFontSize(13, context),
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < _verySmallScreenBreakpoint;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Tugas' : 'Tambah Tugas Baru',
          style: TextStyle(
            fontSize: _getResponsiveFontSize(
              isVerySmallScreen ? 18 : 20,
              context,
            ),
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (courseController.isLoading.value) {
          return _buildLoadingState(context);
        }

        return AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isVerySmallScreen ? 20 : 24,
                  vertical: 24,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Header Card
                      Transform.translate(
                        offset: Offset(0, _slideUpAnimation.value),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  const Color(0xFF007AFF).withOpacity(0.08),
                                  const Color(0xFFAF52DE).withOpacity(0.04),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF007AFF).withOpacity(0.1),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFAF52DE),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.assignment_rounded,
                                    color: Colors.white,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Detail Tugas',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Isi informasi tugas dengan lengkap untuk pengingat yang lebih baik',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey[600],
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Course Selection
                      _buildFormField(
                        label: 'Mata Kuliah',
                        hintText: 'Pilih mata kuliah',
                        icon: Icons.school_rounded,
                        animation: _fadeAnimation,
                        description:
                            'Tugas ini terkait dengan mata kuliah apa?',
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: DropdownButton<int>(
                              value: selectedCourseId,
                              isExpanded: true,
                              underline: const SizedBox(),
                              hint: Text(
                                'Pilih mata kuliah',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 16,
                                ),
                              ),
                              icon: const Icon(
                                Icons.arrow_drop_down_rounded,
                                color: Color(0xFF007AFF),
                              ),
                              items: courseController.courses.map((course) {
                                return DropdownMenuItem<int>(
                                  value: course['id'],
                                  child: Text(
                                    course['nama_mk']?.toString() ?? '-',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.black87,
                                    ),
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  selectedCourseId = val;
                                });
                              },
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 16,
                              ),
                              dropdownColor: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),

                      // Title
                      _buildFormField(
                        label: 'Judul Tugas',
                        hintText: 'Masukkan judul tugas',
                        icon: Icons.title_rounded,
                        animation: _fadeAnimation,
                        description:
                            'Judul yang jelas membantu mengidentifikasi tugas',
                        child: _buildInputField(
                          controller: judulController,
                          hintText:
                              'Contoh: Tugas Matematika Diskrit - Chapter 3',
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Judul tugas tidak boleh kosong';
                            }
                            if (value.length < 3) {
                              return 'Judul terlalu pendek (min. 3 karakter)';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Description
                      _buildFormField(
                        label: 'Deskripsi Tugas',
                        hintText: 'Masukkan deskripsi tugas',
                        icon: Icons.description_rounded,
                        animation: _fadeAnimation,
                        description:
                            'Jelaskan detail tugas yang harus dikerjakan',
                        child: _buildInputField(
                          controller: deskripsiController,
                          hintText:
                              'Contoh: Kerjakan soal nomor 1-10 pada halaman 45...',
                          textInputAction: TextInputAction.newline,
                          maxLines: 4,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Deskripsi tidak boleh kosong';
                            }
                            if (value.length < 10) {
                              return 'Deskripsi terlalu pendek (min. 10 karakter)';
                            }
                            return null;
                          },
                        ),
                      ),

                      // Priority Selection
                      _buildFormField(
                        label: 'Tingkat Prioritas',
                        hintText: 'Pilih tingkat prioritas',
                        icon: Icons.priority_high_rounded,
                        animation: _fadeAnimation,
                        description: 'Tentukan seberapa penting tugas ini',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: priorities.map((priority) {
                                final isSelected = selectedPriority == priority;
                                final priorityColor = _getPriorityColor(
                                  priority,
                                );
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  child: FilterChip(
                                    label: Text(
                                      priority.toUpperCase(),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    selected: isSelected,
                                    onSelected: (_) {
                                      setState(() {
                                        selectedPriority = priority;
                                      });
                                    },
                                    backgroundColor: Colors.white,
                                    selectedColor: priorityColor,
                                    checkmarkColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                      side: BorderSide(
                                        color: isSelected
                                            ? priorityColor
                                            : Colors.grey[300]!,
                                        width: isSelected ? 0 : 1,
                                      ),
                                    ),
                                    elevation: 0,
                                    showCheckmark: true,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _getPriorityColor(
                                  selectedPriority,
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    selectedPriority == 'tinggi'
                                        ? Icons.warning_amber_rounded
                                        : selectedPriority == 'sedang'
                                        ? Icons.schedule_rounded
                                        : Icons.check_circle_outline_rounded,
                                    color: _getPriorityColor(selectedPriority),
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      selectedPriority == 'tinggi'
                                          ? 'Prioritas Tinggi: Selesaikan secepatnya!'
                                          : selectedPriority == 'sedang'
                                          ? 'Prioritas Sedang: Kerjakan dalam waktu dekat'
                                          : 'Prioritas Rendah: Dapat dikerjakan nanti',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Deadline
                      _buildFormField(
                        label: 'Tanggal Deadline',
                        hintText: 'Pilih tanggal deadline',
                        icon: Icons.calendar_today_rounded,
                        animation: _fadeAnimation,
                        description: 'Kapan tugas harus diselesaikan?',
                        child: _buildInputField(
                          controller: deadlineController,
                          hintText: 'DD/MM/YYYY',
                          readOnly: true,
                          onTap: _selectDeadline,
                          suffixIcon: IconButton(
                            icon: const Icon(
                              Icons.calendar_month_rounded,
                              color: Color(0xFF007AFF),
                            ),
                            onPressed: _selectDeadline,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Deadline tidak boleh kosong';
                            }
                            return null;
                          },
                        ),
                      ),

                      const SizedBox(height: 40),

                      // Submit Button
                      Transform.translate(
                        offset: Offset(0, _slideUpAnimation.value),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: AnimatedBuilder(
                            animation: _buttonColorAnimation,
                            builder: (context, child) {
                              return Container(
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF007AFF,
                                      ).withOpacity(0.3),
                                      blurRadius: 20,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ElevatedButton(
                                  onPressed: _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        _buttonColorAnimation.value,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                  ),
                                  child: Obx(() {
                                    return taskController.isLoading.value
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 3,
                                              color: Colors.white,
                                            ),
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                isEdit
                                                    ? Icons.edit_rounded
                                                    : Icons.add_task_rounded,
                                                size: 22,
                                              ),
                                              const SizedBox(width: 10),
                                              Text(
                                                isEdit
                                                    ? 'Update Tugas'
                                                    : 'Simpan Tugas',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: -0.2,
                                                ),
                                              ),
                                            ],
                                          );
                                  }),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Cancel Button (for edit mode)
                      if (isEdit)
                        Transform.translate(
                          offset: Offset(0, _slideUpAnimation.value),
                          child: FadeTransition(
                            opacity: _fadeAnimation,
                            child: SizedBox(
                              height: 56,
                              child: OutlinedButton(
                                onPressed: () => Get.back(),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                    color: Colors.grey,
                                    width: 1,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  foregroundColor: Colors.grey[700],
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 24,
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.close_rounded, size: 20),
                                    SizedBox(width: 10),
                                    Text(
                                      'Batalkan',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
