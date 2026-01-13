import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/course_controller.dart';

class CourseFormPage extends StatefulWidget {
  final Map<String, dynamic>? courseData;

  const CourseFormPage({super.key, this.courseData});

  @override
  State<CourseFormPage> createState() => _CourseFormPageState();
}

class _CourseFormPageState extends State<CourseFormPage>
    with SingleTickerProviderStateMixin {
  final CourseController controller = Get.find<CourseController>();

  final TextEditingController _namaMkController = TextEditingController();
  final TextEditingController _kodeMkController = TextEditingController();
  final TextEditingController _sksController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideUpAnimation;
  late Animation<Color?> _buttonColorAnimation;

  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  static const double _smallScreenBreakpoint = 600;
  static const double _verySmallScreenBreakpoint = 400;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _initializeForm();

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
    final data = widget.courseData;
    if (data != null) {
      _isEditing = true;
      _namaMkController.text = data['nama_mk']?.toString() ?? '';
      _kodeMkController.text = data['kode_mk']?.toString() ?? '';
      _sksController.text = data['sks']?.toString() ?? '';
      _selectedSks = data['sks'] != null
          ? int.tryParse(data['sks'].toString())
          : null;
    }
  }

  final List<int> _sksOptions = [1, 2, 3, 4, 6];
  int? _selectedSks;

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_isEditing) {
        // Update existing course
        Get.snackbar(
          'Berhasil',
          'Mata kuliah berhasil diperbarui',
          backgroundColor: const Color(0xFF34C759),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        Get.back();
      } else {
        // Add new course
        controller.addCourse(
          namaMk: _namaMkController.text.trim(),
          kodeMk: _kodeMkController.text.trim(),
          sks: _selectedSks ?? int.tryParse(_sksController.text) ?? 0,
        );
        Get.snackbar(
          'Berhasil',
          'Mata kuliah berhasil ditambahkan',
          backgroundColor: const Color(0xFF34C759),
          colorText: Colors.white,
          icon: const Icon(Icons.check_circle, color: Colors.white),
        );
        Get.back();
      }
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

  @override
  void dispose() {
    _animationController.dispose();
    _namaMkController.dispose();
    _kodeMkController.dispose();
    _sksController.dispose();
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
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isVerySmallScreen = screenWidth < _verySmallScreenBreakpoint;
    final isSmallScreen = screenWidth < _smallScreenBreakpoint;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah',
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
      body: AnimatedBuilder(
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
                                const Color(0xFF34C759).withOpacity(0.04),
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
                                  color: const Color(0xFF007AFF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.school_rounded,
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
                                      'Informasi Mata Kuliah',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey[800],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Pastikan semua data diisi dengan benar untuk kelengkapan informasi',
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

                    // Course Name
                    _buildFormField(
                      label: 'Nama Mata Kuliah',
                      hintText: 'Masukkan nama mata kuliah',
                      icon: Icons.text_snippet_rounded,
                      animation: _fadeAnimation,
                      description:
                          'Contoh: Matematika Diskrit, Pemrograman Dasar',
                      child: _buildInputField(
                        controller: _namaMkController,
                        hintText: 'Matematika Diskrit',
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama mata kuliah tidak boleh kosong';
                          }
                          if (value.length < 3) {
                            return 'Nama terlalu pendek (min. 3 karakter)';
                          }
                          return null;
                        },
                      ),
                    ),

                    // Course Code
                    _buildFormField(
                      label: 'Kode Mata Kuliah',
                      hintText: 'Masukkan kode mata kuliah',
                      icon: Icons.tag_rounded,
                      animation: _fadeAnimation,
                      description: 'Kode unik untuk identifikasi mata kuliah',
                      child: _buildInputField(
                        controller: _kodeMkController,
                        hintText: 'MK001',
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Kode mata kuliah tidak boleh kosong';
                          }
                          if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(value)) {
                            return 'Kode hanya boleh mengandung huruf dan angka';
                          }
                          return null;
                        },
                      ),
                    ),

                    // SKS Selection
                    _buildFormField(
                      label: 'Jumlah SKS',
                      hintText: 'Pilih atau masukkan jumlah SKS',
                      icon: Icons.assessment_rounded,
                      animation: _fadeAnimation,
                      description: 'Sistem Kredit Semester (1-10 SKS)',
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // SKS Options
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _sksOptions.map((sks) {
                              final isSelected = _selectedSks == sks;
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                child: FilterChip(
                                  label: Text(
                                    '$sks SKS',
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
                                      _selectedSks = sks;
                                      _sksController.text = sks.toString();
                                    });
                                  },
                                  backgroundColor: Colors.white,
                                  selectedColor: const Color(0xFF007AFF),
                                  checkmarkColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: isSelected
                                          ? const Color(0xFF007AFF)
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
                          const SizedBox(height: 16),

                          // Manual Input
                          Text(
                            'Atau masukkan manual',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInputField(
                            controller: _sksController,
                            hintText: 'Masukkan jumlah SKS (1-10)',
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'SKS tidak boleh kosong';
                              }
                              final sks = int.tryParse(value);
                              if (sks == null) {
                                return 'Harap masukkan angka';
                              }
                              if (sks < 1 || sks > 10) {
                                return 'SKS harus antara 1-10';
                              }
                              return null;
                            },
                          ),
                        ],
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
                                onPressed: _submitForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _buttonColorAnimation.value,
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
                                  return controller.isLoading.value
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
                                              _isEditing
                                                  ? Icons.edit_rounded
                                                  : Icons.add_rounded,
                                              size: 22,
                                            ),
                                            const SizedBox(width: 10),
                                            Text(
                                              _isEditing
                                                  ? 'Update Mata Kuliah'
                                                  : 'Simpan Mata Kuliah',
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

                    // Cancel Button
                    if (_isEditing)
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
      ),
    );
  }
}
