import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../courses/controller/course_controller.dart';
import '../controller/schedule_controller.dart';

class ScheduleFormPage extends StatefulWidget {
  final Map<String, dynamic>? scheduleData;

  const ScheduleFormPage({super.key, this.scheduleData});

  @override
  State<ScheduleFormPage> createState() => _ScheduleFormPageState();
}

class _ScheduleFormPageState extends State<ScheduleFormPage> {
  final ScheduleController _scheduleController = Get.find<ScheduleController>();
  final CourseController _courseController = Get.find<CourseController>();

  final RxInt _selectedCourseId = RxInt(0);
  final TextEditingController _roomController = TextEditingController();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  String? _selectedDay;
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;

  final List<String> _days = [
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
    _initializeForm();
    _loadCourses();
  }

  void _initializeForm() {
    final data = widget.scheduleData;
    if (data != null) {
      _isEditing = true;
      _selectedCourseId.value = data['course_id'] ?? 0;
      _selectedDay = data['hari']?.toString();
      _roomController.text = data['ruangan']?.toString() ?? '';

      // Parse waktu
      final startTime = data['jam_mulai']?.toString() ?? '';
      final endTime = data['jam_selesai']?.toString() ?? '';

      if (startTime.isNotEmpty) {
        final parts = startTime.split(':');
        if (parts.length == 2) {
          _selectedStartTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }

      if (endTime.isNotEmpty) {
        final parts = endTime.split(':');
        if (parts.length == 2) {
          _selectedEndTime = TimeOfDay(
            hour: int.parse(parts[0]),
            minute: int.parse(parts[1]),
          );
        }
      }
    }
  }

  void _loadCourses() {
    if (_courseController.courses.isEmpty) {
      _courseController.fetchCourses();
    }
  }

  Future<void> _selectStartTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedStartTime ?? const TimeOfDay(hour: 8, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5E35B1),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF5E35B1),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedStartTime = picked);
    }
  }

  Future<void> _selectEndTime(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedEndTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF5E35B1),
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF5E35B1),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedEndTime = picked);
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCourseId.value == 0) {
      Get.snackbar(
        'Peringatan',
        'Pilih mata kuliah terlebih dahulu',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (_selectedDay == null) {
      Get.snackbar(
        'Peringatan',
        'Pilih hari terlebih dahulu',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    if (_selectedStartTime == null || _selectedEndTime == null) {
      Get.snackbar(
        'Peringatan',
        'Pilih waktu mulai dan selesai',
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
      return;
    }

    final startTimeStr =
        '${_selectedStartTime!.hour.toString().padLeft(2, '0')}:'
        '${_selectedStartTime!.minute.toString().padLeft(2, '0')}';

    final endTimeStr =
        '${_selectedEndTime!.hour.toString().padLeft(2, '0')}:'
        '${_selectedEndTime!.minute.toString().padLeft(2, '0')}';

    final data = {
      'course_id': _selectedCourseId.value,
      'hari': _selectedDay!,
      'jam_mulai': startTimeStr,
      'jam_selesai': endTimeStr,
      'ruangan': _roomController.text.trim(),
    };

    if (_isEditing) {
      // _scheduleController.updateSchedule(widget.scheduleData!['id'], data);
      Get.back(result: true);
    } else {
      _scheduleController.addSchedule(data);
    }
  }

  String? _validateTime(TimeOfDay? time) {
    if (time == null) return 'Waktu harus diisi';
    return null;
  }

  @override
  void dispose() {
    _roomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Jadwal' : 'Jadwal Baru',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
            letterSpacing: -0.3,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.close_rounded, size: 24),
            style: IconButton.styleFrom(
              backgroundColor: Colors.grey.shade100,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Container(
                  padding: const EdgeInsets.all(20),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF7E57C2), Color(0xFF5E35B1)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.3),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.schedule_rounded,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Informasi Jadwal',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isEditing
                                  ? 'Perbarui informasi jadwal kuliah'
                                  : 'Tambahkan jadwal kuliah baru',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Course Selection
                _buildSection(
                  title: 'Mata Kuliah',
                  icon: Icons.school_rounded,
                  child: Obx(() {
                    final courses = _courseController.courses;
                    final isLoading = _courseController.isLoading.value;

                    if (isLoading) {
                      return Container(
                        height: 56,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF5E35B1),
                          ),
                        ),
                      );
                    }

                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: DropdownButton<int>(
                        value: _selectedCourseId.value == 0
                            ? null
                            : _selectedCourseId.value,
                        isExpanded: true,
                        underline: const SizedBox(),
                        hint: Text(
                          'Pilih mata kuliah',
                          style: TextStyle(color: Colors.grey.shade500),
                        ),
                        icon: Icon(
                          Icons.arrow_drop_down_rounded,
                          color: Colors.grey.shade500,
                        ),
                        items: [
                          const DropdownMenuItem<int>(
                            value: null,
                            child: Text(
                              'Pilih mata kuliah',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                          ...courses.map((course) {
                            return DropdownMenuItem<int>(
                              value: course['id'],
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    course['nama_mk']?.toString() ?? '-',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  if (course['kode_mk']
                                          ?.toString()
                                          .isNotEmpty ??
                                      false)
                                    Text(
                                      course['kode_mk'].toString(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          _selectedCourseId.value = value ?? 0;
                        },
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 20),

                // Day Selection
                _buildSection(
                  title: 'Hari',
                  icon: Icons.calendar_today_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _days.length,
                          itemBuilder: (context, index) {
                            final day = _days[index];
                            final isSelected = _selectedDay == day;

                            return Container(
                              margin: EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(
                                  day,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey.shade700,
                                  ),
                                ),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedDay = day);
                                },
                                backgroundColor: Colors.white,
                                selectedColor: const Color(0xFF5E35B1),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(
                                    color: isSelected
                                        ? const Color(0xFF5E35B1)
                                        : Colors.grey.shade300,
                                  ),
                                ),
                                elevation: 0,
                              ),
                            );
                          },
                        ),
                      ),
                      if (_selectedDay != null) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF5E35B1).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF5E35B1).withOpacity(0.2),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: const Color(0xFF5E35B1),
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Dipilih: $_selectedDay',
                                style: const TextStyle(
                                  color: Color(0xFF5E35B1),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Time Selection
                _buildSection(
                  title: 'Waktu',
                  icon: Icons.access_time_rounded,
                  child: Row(
                    children: [
                      // Start Time
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Mulai',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => _selectStartTime(context),
                              child: Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedStartTime != null
                                        ? const Color(0xFF5E35B1)
                                        : Colors.grey.shade300,
                                    width: _selectedStartTime != null ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      color: _selectedStartTime != null
                                          ? const Color(0xFF5E35B1)
                                          : Colors.grey.shade500,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _selectedStartTime != null
                                            ? _selectedStartTime!.format(
                                                context,
                                              )
                                            : 'Pilih waktu',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: _selectedStartTime != null
                                              ? Colors.black87
                                              : Colors.grey.shade500,
                                          fontWeight: _selectedStartTime != null
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 16),

                      // End Time
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Selesai',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () => _selectEndTime(context),
                              child: Container(
                                height: 56,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _selectedEndTime != null
                                        ? const Color(0xFF5E35B1)
                                        : Colors.grey.shade300,
                                    width: _selectedEndTime != null ? 2 : 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      color: _selectedEndTime != null
                                          ? const Color(0xFF5E35B1)
                                          : Colors.grey.shade500,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        _selectedEndTime != null
                                            ? _selectedEndTime!.format(context)
                                            : 'Pilih waktu',
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: _selectedEndTime != null
                                              ? Colors.black87
                                              : Colors.grey.shade500,
                                          fontWeight: _selectedEndTime != null
                                              ? FontWeight.w500
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Room
                _buildSection(
                  title: 'Ruangan',
                  icon: Icons.location_on_rounded,
                  child: TextFormField(
                    controller: _roomController,
                    decoration: InputDecoration(
                      hintText: 'Contoh: A101, Lab Komputer, Ruang 301',
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(
                          color: Color(0xFF5E35B1),
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      prefixIcon: Icon(
                        Icons.location_on_rounded,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Ruangan harus diisi';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 40),

                // Action Buttons
                Row(
                  children: [
                    // Cancel Button
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.grey.shade700,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: Colors.grey.shade300),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Batal',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Submit Button
                    Expanded(
                      flex: 2,
                      child: Obx(() {
                        final isLoading = _scheduleController.isLoading.value;

                        return ElevatedButton(
                          onPressed: isLoading ? null : _submitForm,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF5E35B1),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                            shadowColor: const Color(
                              0xFF5E35B1,
                            ).withOpacity(0.3),
                            disabledBackgroundColor: const Color(
                              0xFF5E35B1,
                            ).withOpacity(0.5),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isEditing
                                          ? Icons.save_rounded
                                          : Icons.add_rounded,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      _isEditing ? 'Update' : 'Simpan',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                        );
                      }),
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

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: const Color(0xFF5E35B1).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 18, color: const Color(0xFF5E35B1)),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
