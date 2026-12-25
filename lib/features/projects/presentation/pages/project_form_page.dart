import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_controller.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_provider.dart';

class ProjectFormPage extends ConsumerStatefulWidget {
  // ConsumerStatefulWidget adalah versi StatefulWidget yang memungkinkan state-nya mengakses ref dari Riverpod
  const ProjectFormPage({super.key, this.project});

  final Project? project; // ini penentu post atau update, kalo di isi pas dipanggil maka artinya update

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
  bool _isUploadingImage = false;
  bool _saving = false;
  String? _createdProjectId;
  bool _createdWithoutId = false;
  String? _progress;
  final List<File> _pendingImages = [];
  final Set<String> _deletingImageIds = {};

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
  Future<void> _handleSave() async {
    if (_saving) return;
    if (_createdProjectId != null) {
      await _uploadPendingImages();
      return;
    }
    if (_createdWithoutId) return;
    // untuk post dan update
    FocusScope.of(context)
        .unfocus(); // // Menutup keyboard sebelum proses penyimpanan.

    if (!_formKey.currentState!.validate()) {
      return; // // Memastikan seluruh input yang wajib sudah valid.
    }

    if (_startDate !=
            null && // ini cek tanggal selesai ga boleh sebelum tanggal mulai
        _finishedDate != null &&
        _finishedDate!.isBefore(_startDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Finished date cannot be before start date'),
        ),
      );
      return;
    }

    final controller = ref.read(
      projectControllerProvider.notifier,
    ); // ambil fungsi untuk CRUD dari controller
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
    setState(() {
      _saving = true;
      _progress = widget.project == null ? 'Creating Project...' : null;
    });
    final created = widget.project == null
        ? await controller.createProject(
            // fungsi post
            projectName: projectName,
            category: category,
            description: description,
            startDate: startDate,
            finishedDate: finishedDate,
            githubRepositoryUrl: githubRepositoryUrl,
          )
        : null;
    final updated = widget.project == null
        ? null
        : await controller.updateProject(
            // fungsi update
            id: widget.project!.id,
            projectName: projectName,
            category: category,
            description: description,
            startDate: startDate,
            finishedDate: finishedDate,
            githubRepositoryUrl: githubRepositoryUrl,
          );

    if (!mounted) return;

    if (created != null) {
      _createdProjectId = created.id;
      setState(() => _saving = false);
      if (_pendingImages.isEmpty) {
        Navigator.of(context).pop(true);
        return;
      }
      await _uploadPendingImages();
      return;
    }
    if (updated == true) {
      // jika success either post or update, maka tutup halamannya
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(projectControllerProvider).error;
      if (widget.project == null && error is FormatException) {
        setState(() => _createdWithoutId = true);
        ref.invalidate(projectsProvider);
        _showMessage(
          'Project was created, but its ID was missing. Return to the list and upload images from Edit.',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          // jika error tampilkan snackbar error (snackbar notifikasi yang dibawah dan popup gitu)
          SnackBar(
            content: Text(
              "Failed to save project: ${error ?? 'Unknown error'}",
            ),
          ),
        );
      }
    }
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _pickAndUploadImage() async {
    if (widget.project == null) {
      if (_saving) return;
      try {
        for (final picked in await ImagePicker().pickMultiImage()) {
          final extension = picked.name.split('.').last.toLowerCase();
          if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
            _showMessage('${picked.name}: choose a JPEG, PNG, or WebP image.');
            continue;
          }
          final file = File(picked.path);
          try {
            if (await file.length() > 5 * 1024 * 1024) {
              _showMessage('${picked.name}: image must be 5 MiB or smaller.');
              continue;
            }
            if (mounted) setState(() => _pendingImages.add(file));
          } catch (error) {
            _showMessage('Could not read ${picked.name}: $error');
          }
        }
      } catch (error) {
        if (mounted) _showMessage('Could not open image gallery: $error');
      }
      return;
    }
    if (widget.project == null ||
        _isUploadingImage ||
        _deletingImageIds.isNotEmpty) {
      return;
    }
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    final extension = picked.name.split('.').last.toLowerCase();
    if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
      _showMessage('Choose a JPEG, PNG, or WebP image.');
      return;
    }
    final file = File(picked.path);
    try {
      if (await file.length() > 5 * 1024 * 1024) {
        if (mounted) _showMessage('Image must be 5 MiB or smaller.');
        return;
      }
    } catch (error) {
      if (mounted) _showMessage('Could not read selected image: $error');
      return;
    }
    if (!mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Upload Project Image?'),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(file, height: 220, fit: BoxFit.cover),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Upload'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isUploadingImage = true);
    try {
      await ref
          .read(projectControllerProvider.notifier)
          .uploadProjectImage(widget.project!.id, file);
      if (!mounted) return;
      ref.invalidate(projectImagesProvider(widget.project!.id));
      ref.invalidate(projectsProvider);
      _showMessage('Project image uploaded successfully.');
    } catch (error) {
      if (mounted) _showMessage('Image upload failed: ${_errorMessage(error)}');
    } finally {
      if (mounted) setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _uploadPendingImages() async {
    final id = _createdProjectId;
    if (id == null || _saving || _isUploadingImage || _pendingImages.isEmpty) {
      return;
    }
    setState(() {
      _saving = true;
      _isUploadingImage = true;
    });
    final failed = <File>[];
    var uploaded = false;
    final total = _pendingImages.length;
    for (var i = 0; i < total; i++) {
      final file = _pendingImages[i];
      if (!mounted) return;
      setState(() => _progress = 'Uploading image ${i + 1} of $total...');
      try {
        await ref
            .read(projectControllerProvider.notifier)
            .uploadProjectImage(id, file);
        uploaded = true;
      } catch (_) {
        failed.add(file);
      }
    }
    if (!mounted) return;
    setState(() {
      _pendingImages
        ..clear()
        ..addAll(failed);
      _progress = null;
      _isUploadingImage = false;
      _saving = false;
    });
    ref.invalidate(projectImagesProvider(id));
    if (uploaded) ref.invalidate(projectsProvider);
    if (failed.isEmpty) {
      Navigator.of(context).pop(true);
    } else {
      _showMessage(
        'Project created, but ${failed.length} image(s) failed. Retry below or finish and upload in Edit.',
      );
    }
  }

  Future<void> _deleteImage(ProjectImage image) async {
    if (_isUploadingImage || _deletingImageIds.isNotEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Image?'),
        content: Text(
          'This image will be removed from ${widget.project!.projectName ?? 'this project'}. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _deletingImageIds.add(image.id));
    try {
      await ref
          .read(projectControllerProvider.notifier)
          .deleteProjectImage(widget.project!.id, image.id);
      if (!mounted) return;
      ref.invalidate(projectImagesProvider(widget.project!.id));
      ref.invalidate(projectsProvider);
      _showMessage('Project image deleted successfully.');
    } catch (error) {
      if (mounted) {
        _showMessage('Image deletion failed: ${_errorMessage(error)}');
      }
    } finally {
      if (mounted) setState(() => _deletingImageIds.remove(image.id));
    }
  }

  String _errorMessage(Object error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map && data['message'] != null) {
        return data['message'].toString();
      }
      return error.message ?? 'Please try again.';
    }
    return error.toString();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _buildImagesSection() {
    final project = widget.project;
    if (project == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickAndUploadImage,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Add Image'),
          ),
          const Text('JPEG, PNG, or WebP • up to 5 MiB per image'),
          if (_progress != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(_progress!),
            ),
          if (_createdWithoutId)
            TextButton(
              onPressed: _saving
                  ? null
                  : () => Navigator.of(context).pop(false),
              child: const Text('Return to Projects'),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _pendingImages
                .map(
                  (file) => SizedBox(
                    width: 112,
                    height: 112,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(file, fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: IconButton.filledTonal(
                            tooltip: 'Remove selected image',
                            onPressed: _saving
                                ? null
                                : () => setState(
                                    () => _pendingImages.remove(file),
                                  ),
                            icon: const Icon(Icons.close),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
          if (_createdProjectId != null && _pendingImages.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Failed: ${_pendingImages.map((file) => file.uri.pathSegments.last).join(', ')}',
                ),
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: const Text('Finish and retry later in Edit'),
                ),
              ],
            ),
        ],
      );
    }
    final imagesAsync = ref.watch(projectImagesProvider(project.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _isUploadingImage || _deletingImageIds.isNotEmpty
                ? null
                : _pickAndUploadImage,
            icon: _isUploadingImage
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.add_photo_alternate_outlined),
            label: Text(_isUploadingImage ? 'Uploading...' : 'Add Image'),
          ),
        ),
        const SizedBox(height: 12),
        imagesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Column(
            children: [
              const Text('Could not load project images.'),
              TextButton(
                onPressed: () =>
                    ref.invalidate(projectImagesProvider(project.id)),
                child: const Text('Try again'),
              ),
            ],
          ),
          data: (images) => images.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No images yet.'),
                  ),
                )
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: images
                      .map(
                        (image) => SizedBox(
                          width: 132,
                          height: 132,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: image.imageUrl == null
                                    ? const ColoredBox(
                                        color: AppColors.soft,
                                        child: Icon(
                                          Icons.broken_image_outlined,
                                        ),
                                      )
                                    : CachedNetworkImage(
                                        imageUrl: image.imageUrl!,
                                        fit: BoxFit.cover,
                                        placeholder: (_, _) => const ColoredBox(
                                          color: AppColors.soft,
                                          child: Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          ),
                                        ),
                                        errorWidget: (_, _, _) =>
                                            const ColoredBox(
                                              color: AppColors.soft,
                                              child: Icon(
                                                Icons.broken_image_outlined,
                                              ),
                                            ),
                                      ),
                              ),
                              Positioned(
                                top: 4,
                                right: 4,
                                child: IconButton.filledTonal(
                                  tooltip: 'Delete image',
                                  onPressed:
                                      _isUploadingImage ||
                                          _deletingImageIds.isNotEmpty
                                      ? null
                                      : () => _deleteImage(image),
                                  icon: _deletingImageIds.contains(image.id)
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.delete_outline),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final createState = ref.watch(projectControllerProvider);

    final isSaving = _saving || createState.isLoading;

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

                _buildSectionTitle('Project Images'),

                const SizedBox(height: 14),
                _buildImagesSection(),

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
                                _createdProjectId != null
                                    ? 'Retry failed uploads'
                                    : widget.project == null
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
