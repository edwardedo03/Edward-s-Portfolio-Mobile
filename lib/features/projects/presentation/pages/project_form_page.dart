import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_controller.dart';

class ProjectFormPage extends ConsumerStatefulWidget {
  // ConsumerStatefulWidget adalah versi StatefulWidget yang memungkinkan state-nya mengakses ref dari Riverpod
  const ProjectFormPage({super.key, this.project});

  final Project? project;  // ini penentu post atau update, kalo di isi pas dipanggil maka artinya update

  @override
  ConsumerState<ProjectFormPage> createState() => _ProjectFormPageState();
}

class _ProjectFormPageState extends ConsumerState<ProjectFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Controller untuk mengambil isi TextField.
  final _projectNameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _githubUrlController = TextEditingController();

  // Menyimpan tanggal yang dipilih.
  DateTime? _startDate;
  DateTime? _finishedDate;

  @override
  void initState() {
    super.initState();
    final project = widget.project;
    _projectNameController.text = project?.projectName ?? '';
    _categoryController.text = project?.category ?? '';
    _descriptionController.text = project?.description ?? '';
    _githubUrlController.text = project?.githubRepositoryUrl ?? '';
    _startDate = DateTime.tryParse(project?.startDate ?? '');
    _finishedDate = DateTime.tryParse(project?.finishedDate ?? '');
  }

  @override
  void dispose() {
    _projectNameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _githubUrlController.dispose();
    super.dispose();
  }

  // Membuka date picker.
  Future<void> _selectDate({required bool isStartDate}) async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? _startDate ?? DateTime.now()
          : _finishedDate ?? _startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startDate = selectedDate;

        // Kalau tanggal selesai lebih awal dari tanggal mulai,
        // kosongkan tanggal selesai.
        if (_finishedDate != null && _finishedDate!.isBefore(selectedDate)) {
          _finishedDate = null;
        }
      } else {
        _finishedDate = selectedDate;
      }
    });
  }

  // Format tanggal untuk ditampilkan.
  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';

    return DateFormat('dd MMM yyyy').format(date);
  }

  // Validasi form dan simpan project.
  Future<void> _handleSave() async { // untuk post dan update
    FocusScope.of(context)
        .unfocus(); // // Menutup keyboard sebelum proses penyimpanan.

    if (!_formKey.currentState!.validate()) {
      return; // // Memastikan seluruh input yang wajib sudah valid.
    }

    if (_startDate != null && // ini cek tanggal selesai ga boleh sebelum tanggal mulai
        _finishedDate != null &&
        _finishedDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Finished date cannot be before start date'),
        ),
      );
      return;
    }

    final controller = ref.read(projectControllerProvider.notifier); // ambil fungsi untuk CRUD dari controller
    final projectName = _projectNameController.text.trim();
    final category = _categoryController.text;
    final description = _descriptionController.text;
    final startDate = _startDate == null
        ? null
        : DateFormat('yyyy-MM-dd').format(_startDate!);
    final finishedDate = _finishedDate == null
        ? null
        : DateFormat('yyyy-MM-dd').format(_finishedDate!);
    final githubRepositoryUrl = _githubUrlController.text;
    final success = widget.project == null
        ? await controller.createProject( // fungsi post
            projectName: projectName,
            category: category,
            description: description,
            startDate: startDate,
            finishedDate: finishedDate,
            githubRepositoryUrl: githubRepositoryUrl,
          )
        : await controller.updateProject( // fungsi update
            id: widget.project!.id,
            projectName: projectName,
            category: category,
            description: description,
            startDate: startDate,
            finishedDate: finishedDate,
            githubRepositoryUrl: githubRepositoryUrl,
          );

    if (!mounted) return;

    if (success) { // jika success either post or update, maka tutup halamannya
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(projectControllerProvider).error;

      ScaffoldMessenger.of(context).showSnackBar( // jika error tampilkan snackbar error (snackbar notifikasi yang dibawah dan popup gitu)
        SnackBar(
          content: Text("Failed to save project: ${error ?? 'Unknown error'}"),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(projectControllerProvider);

    final isSaving =
        createState.isLoading; // awalnya loading dulu, belom berhasil (save)

    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 20,
        title: Text(
          widget.project == null ? 'Add Project' : 'Edit Project',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // PROJECT INFORMATION
                _buildSectionTitle('Project Information'),

                const SizedBox(height: 16),

                _buildLabel('Project Name'),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _projectNameController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'Enter project name',
                    icon: Icons.work_outline_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Project name is required';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                _buildLabel('Category'),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _categoryController,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hint: 'e.g. Web Development, AI, Mobile',
                    icon: Icons.category_outlined,
                  ),
                ),

                const SizedBox(height: 20),

                _buildLabel('Description'),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _descriptionController,
                  maxLines: 5,
                  minLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration:
                      _inputDecoration(
                        hint: 'Describe your project...',
                        icon: Icons.description_outlined,
                      ).copyWith(
                        alignLabelWithHint: true,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                ),

                const SizedBox(height: 30),

                // PROJECT TIMELINE
                _buildSectionTitle('Project Timeline'),

                const SizedBox(height: 16),

                _buildLabel('Start Date'),

                const SizedBox(height: 8),

                _buildDateField(
                  date: _startDate,
                  onTap: () => _selectDate(isStartDate: true),
                  onClear: () => setState(() {
                    _startDate = null;
                    _finishedDate = null;
                  }),
                ),

                const SizedBox(height: 20),

                _buildLabel('Finished Date'),

                const SizedBox(height: 8),

                _buildDateField(
                  date: _finishedDate,
                  onTap: _startDate == null
                      ? null
                      : () => _selectDate(isStartDate: false),
                  onClear: () => setState(() => _finishedDate = null),
                ),

                const SizedBox(height: 30),

                // REPOSITORY
                _buildSectionTitle('Project Links'),

                const SizedBox(height: 16),

                _buildLabel('GitHub Repository URL'),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _githubUrlController,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  decoration: _inputDecoration(
                    hint: 'https://github.com/username/repository',
                    icon: Icons.link_rounded,
                  ),
                  validator: (value) {
                    final url = value?.trim() ?? '';

                    if (url.isEmpty) return null;

                    final uri = Uri.tryParse(url);

                    if (uri == null ||
                        !uri.hasScheme ||
                        !uri.hasAuthority ||
                        (uri.scheme != 'http' && uri.scheme != 'https')) {
                      return 'Enter a valid URL';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // IMAGE PLACEHOLDER
                _buildSectionTitle('Project Images'),

                const SizedBox(height: 14),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 24,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.image_outlined,
                        color: AppColors.primary,
                        size: 32,
                      ),

                      const SizedBox(height: 10),

                      Text(
                        'Image upload',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.foreground,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        'Image selection and upload will be '
                        'available in the next development stage.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isSaving ? null : _handleSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child:
                        isSaving // kalo lagi save tampilin tombol muter
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : Row(
                            // kalo lagi ga save, tampilin button normal aja
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save_outlined, size: 19),
                              SizedBox(width: 9),
                              Text(
                                widget.project == null
                                    ? 'Save Project'
                                    : 'Save Changes',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        color: AppColors.foreground,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: AppColors.foreground,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: AppColors.subtle, fontSize: 12),
      prefixIcon: Icon(icon, color: AppColors.muted, size: 19),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.error, width: 1.5),
      ),
    );
  }

  Widget _buildDateField({
    required DateTime? date,
    required VoidCallback? onTap,
    required VoidCallback onClear,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 19,
              color: AppColors.muted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _formatDate(date),
                style: TextStyle(
                  color: date == null ? AppColors.subtle : AppColors.foreground,
                  fontSize: 13,
                ),
              ),
            ),
            if (date != null)
              IconButton(
                tooltip: 'Clear date',
                visualDensity: VisualDensity.compact,
                onPressed: onClear,
                icon: const Icon(Icons.close_rounded, size: 18),
              )
            else
              Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
