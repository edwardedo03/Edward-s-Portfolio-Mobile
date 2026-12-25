import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/certificates/data/models/certificate.dart';
import 'package:portfolio_mobile/features/certificates/presentation/providers/certificates_controller.dart';
import 'package:portfolio_mobile/features/certificates/presentation/providers/certificates_provider.dart';

class CertificateFormPage extends ConsumerStatefulWidget {
  const CertificateFormPage({super.key, this.certificate});

  final Certificate? certificate;

  @override
  ConsumerState<CertificateFormPage> createState() =>
      _CertificateFormPageState();
}

class _CertificateFormPageState extends ConsumerState<CertificateFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _authorityController = TextEditingController();
  final _urlController = TextEditingController();
  DateTime? _dateObtained;
  bool _saving = false;
  bool _uploading = false;
  String? _createdCertificateId;
  bool _createdWithoutId = false;
  String? _progress;
  final List<File> _pendingImages = [];
  final Set<String> _deletingImages = {};

  bool get _isEditing => widget.certificate != null;

  @override
  void initState() {
    super.initState();
    final certificate = widget.certificate;
    _nameController.text = certificate?.certificateName ?? '';
    _categoryController.text = certificate?.category ?? '';
    _authorityController.text = certificate?.certificateAuthority ?? '';
    _urlController.text = certificate?.credentialUrl ?? '';
    _dateObtained = certificate?.dateObtained;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _authorityController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateObtained ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) setState(() => _dateObtained = date);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (_createdCertificateId != null) {
      await _uploadPendingImages();
      return;
    }
    if (_createdWithoutId) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _progress = _isEditing ? null : 'Creating Certificate...';
    });
    final certificate = Certificate(
      id: widget.certificate?.id ?? '',
      certificateName: _optional(_nameController.text),
      category: _optional(_categoryController.text),
      certificateAuthority: _optional(_authorityController.text),
      dateObtained: _dateObtained,
      credentialUrl: _optional(_urlController.text),
    );
    final controller = ref.read(certificatesControllerProvider.notifier);
    final created = _isEditing ? null : await controller.create(certificate);
    final success = _isEditing
        ? await controller.save(certificate, isNew: false)
        : false;
    if (!mounted) return;
    if (created != null) {
      _createdCertificateId = created.id;
      setState(() => _saving = false);
      if (_pendingImages.isEmpty) {
        Navigator.of(context).pop(true);
        return;
      }
      await _uploadPendingImages();
      return;
    }
    setState(() {
      _saving = false;
      _progress = null;
    });
    if (success) {
      Navigator.of(context).pop(true);
    } else {
      final error = ref.read(certificatesControllerProvider).error;
      if (!_isEditing && error is FormatException) {
        setState(() => _createdWithoutId = true);
        ref.invalidate(certificatesProvider);
        _message(
          'Certificate was created, but its ID was missing. Return to the list and upload images from Edit.',
        );
      } else {
        _message(
          'Could not ${_isEditing ? 'update' : 'create'} certificate: ${_errorText(error)}',
        );
      }
    }
  }

  String? _optional(String value) {
    final text = value.trim();
    return text.isEmpty ? null : text;
  }

  String _errorText(Object? error) {
    if (error is DioException) {
      final message = error.response?.data;
      if (message is Map && message['message'] != null) {
        return message['message'].toString();
      }
      return error.message ?? 'Please try again.';
    }
    return error?.toString() ?? 'Unknown error';
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _pickImage() async {
    if (!_isEditing) {
      if (_saving) return;
      try {
        for (final picked in await ImagePicker().pickMultiImage()) {
          final extension = picked.name.split('.').last.toLowerCase();
          if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
            _message('${picked.name}: choose a JPEG, PNG, or WebP image.');
            continue;
          }
          final file = File(picked.path);
          try {
            if (await file.length() > 5 * 1024 * 1024) {
              _message('${picked.name}: image must be 5 MiB or smaller.');
              continue;
            }
            if (mounted) setState(() => _pendingImages.add(file));
          } catch (error) {
            _message('Could not read ${picked.name}: $error');
          }
        }
      } catch (error) {
        if (mounted) _message('Could not open image gallery: $error');
      }
      return;
    }
    if (_uploading || _deletingImages.isNotEmpty) return;
    XFile? picked;
    try {
      picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    } catch (error) {
      if (mounted) _message('Could not open image gallery: $error');
      return;
    }
    if (picked == null || !mounted) return;
    final extension = picked.name.split('.').last.toLowerCase();
    if (!{'jpg', 'jpeg', 'png', 'webp'}.contains(extension)) {
      _message('Choose a JPEG, PNG, or WebP image.');
      return;
    }
    final file = File(picked.path);
    try {
      if (await file.length() > 5 * 1024 * 1024) {
        if (mounted) _message('Image must be 5 MiB or smaller.');
        return;
      }
    } catch (error) {
      if (mounted) _message('Could not read selected image: $error');
      return;
    }
    if (!mounted) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Upload Certificate Image?'),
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
    if (accepted != true || !mounted) return;
    setState(() => _uploading = true);
    try {
      await ref
          .read(certificatesControllerProvider.notifier)
          .uploadImage(widget.certificate!.id, file);
      if (!mounted) return;
      ref.invalidate(certificateImagesProvider(widget.certificate!.id));
      ref.invalidate(certificatesProvider);
      _message('Certificate image uploaded.');
    } catch (error) {
      if (mounted) _message('Image upload failed: ${_errorText(error)}');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _uploadPendingImages() async {
    final id = _createdCertificateId;
    if (id == null || _saving || _uploading || _pendingImages.isEmpty) {
      return;
    }
    setState(() {
      _saving = true;
      _uploading = true;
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
            .read(certificatesControllerProvider.notifier)
            .uploadImage(id, file);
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
      _uploading = false;
      _saving = false;
    });
    ref.invalidate(certificateImagesProvider(id));
    if (uploaded) ref.invalidate(certificatesProvider);
    if (failed.isEmpty) {
      Navigator.of(context).pop(true);
    } else {
      _message(
        'Certificate created, but ${failed.length} image(s) failed. Retry below or finish and upload in Edit.',
      );
    }
  }

  Future<void> _deleteImage(CertificateImage image) async {
    if (_uploading || _deletingImages.isNotEmpty) return;
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Certificate Image?'),
        content: const Text('This image will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(() => _deletingImages.add(image.id));
    try {
      await ref
          .read(certificatesControllerProvider.notifier)
          .deleteImage(widget.certificate!.id, image.id);
      if (!mounted) return;
      ref.invalidate(certificateImagesProvider(widget.certificate!.id));
      ref.invalidate(certificatesProvider);
      _message('Certificate image deleted.');
    } catch (error) {
      if (mounted) _message('Image deletion failed: ${_errorText(error)}');
    } finally {
      if (mounted) setState(() => _deletingImages.remove(image.id));
    }
  }

  Widget _imagesSection() {
    final certificate = widget.certificate;
    if (certificate == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickImage,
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
              child: const Text('Return to Certificates'),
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
          if (_createdCertificateId != null && _pendingImages.isNotEmpty)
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
    final images = ref.watch(certificateImagesProvider(certificate.id));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: _uploading || _deletingImages.isNotEmpty
              ? null
              : _pickImage,
          icon: _uploading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_photo_alternate_outlined),
          label: Text(_uploading ? 'Uploading...' : 'Add Image'),
        ),
        const SizedBox(height: 12),
        images.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Column(
            children: [
              const Text('Could not load certificate images.'),
              TextButton(
                onPressed: () =>
                    ref.invalidate(certificateImagesProvider(certificate.id)),
                child: const Text('Try again'),
              ),
            ],
          ),
          data: (items) => items.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No images yet.'),
                  ),
                )
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: items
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
                                      _uploading || _deletingImages.isNotEmpty
                                      ? null
                                      : () => _deleteImage(image),
                                  icon: _deletingImages.contains(image.id)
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Certificate' : 'Add Certificate'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Certificate Name',
                ),
              ),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
              ),
              TextFormField(
                controller: _authorityController,
                decoration: const InputDecoration(
                  labelText: 'Certificate Authority',
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(
                  _dateObtained == null
                      ? 'Date Obtained (optional)'
                      : '${_dateObtained!.year}-${_dateObtained!.month.toString().padLeft(2, '0')}-${_dateObtained!.day.toString().padLeft(2, '0')}',
                ),
              ),
              TextFormField(
                controller: _urlController,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Credential URL (optional)',
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final uri = Uri.tryParse(text);
                  if (uri == null ||
                      !uri.hasAuthority ||
                      !{'http', 'https'}.contains(uri.scheme)) {
                    return 'Enter a valid HTTP or HTTPS URL.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Certificate Images',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              _imagesSection(),
              const SizedBox(height: 28),
              SizedBox(
                height: 50,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _createdCertificateId != null
                              ? 'Retry failed uploads'
                              : _isEditing
                              ? 'Save Changes'
                              : 'Save Certificate',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
