import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/projects/presentation/pages/project_form_page.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_controller.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_provider.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool>(
            CupertinoPageRoute(builder: (context) => const ProjectFormPage()),
          );
          if (saved == true && context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Project and images saved successfully.'),
              ),
            );
          }
        },
        backgroundColor: AppColors.foreground,
        foregroundColor: AppColors.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add_rounded, size: 24),
        label: const Text('Add Project'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Projects',
                style: TextStyle(
                  color: AppColors.foreground,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 18),

              SearchBar(
                constraints: const BoxConstraints(minHeight: 40, maxHeight: 40),
                hintText: 'Find projects...',
                leading: const Icon(Icons.search),
                elevation: const WidgetStatePropertyAll(0.5),
                backgroundColor: WidgetStatePropertyAll(AppColors.soft),
                padding: const WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: 16),
                ),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onChanged: (value) {},
              ),

              const SizedBox(height: 18),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 5),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '3 Proyek',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      'Sorted from newest',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              Expanded(
                child: projectsAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  ),

                  error: (error, stackTrace) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_outlined,
                          size: 42,
                          color: AppColors.subtle,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Gagal memuat project',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.foreground,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Periksa koneksi ke backend.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            ref.invalidate(projectsProvider);
                          },
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  ),

                  data: (projects) {
                    return RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () async {
                        await ref.refresh(projectsProvider.future);
                      },
                      child: projects.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                SizedBox(height: 120),
                                Icon(
                                  Icons.folder_open_outlined,
                                  size: 48,
                                  color: AppColors.subtle,
                                ),
                                SizedBox(height: 12),
                                Center(
                                  child: Text(
                                    'Belum ada project.',
                                    style: TextStyle(color: AppColors.muted),
                                  ),
                                ),
                              ],
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: projects.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                return _ProjectCard(project: projects[index]);
                              },
                            ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends ConsumerStatefulWidget {
  final Project project;

  const _ProjectCard({required this.project});

  @override
  ConsumerState<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends ConsumerState<_ProjectCard> {
  bool _isConfirmingDelete =
      false; // lagi buka dialog confirm mau delete apa ngga
  bool _isDeleting = false; // lagi deleting (loading delete)

  Project get project => widget.project;

  Future<void> _confirmDelete() async {
    // fungsi delete project
    if (_isConfirmingDelete ||
        _isDeleting ||
        ref.read(projectControllerProvider).isLoading) {
      return;
    }

    setState(() => _isConfirmingDelete = true); // ubah lagi confirming
    final confirmed = await showDialog<bool>(
      // ini tampilan dialog confirming delete
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          'Delete Project?',
          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.error),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Project: ${project.projectName ?? 'Untitled Project'}",
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 6),

            Text(
              'will be deleted. This action cannot be undone.',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.foreground),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (!mounted) return; // mounted artinya widgetnya masih terpasang/kepake ga, disini artinya !mounted = lagi ga dipake maka return (tutup widgetnya)
    setState(
      () => _isConfirmingDelete = false,
    ); // set status lagi ga buka dialog
    if (confirmed != true) return;
    // di if ini kalo pencet button ga mau hapus langsung tutup dialog

    // kalo mencet mau hapus, otomatis lanjut ke sini
    setState(() => _isDeleting = true); // kalo jawab hapus, maka
    final success = await ref
        .read(
          projectControllerProvider.notifier,
        ) // panggil function controller delete
        .deleteProject(project.id); // dengan id berikut
    if (!mounted) return; // disini kalo masih proses delete tapi dah mencet/pindah halaman maka ga lanjut ke code selanjutnya

    setState(
      () => _isDeleting = false,
    ); // set isdeleting jadi false (lagi ga loading delete)
    final error = ref.read(projectControllerProvider).error; // buat jaga2 aja, kalo success ga berhasil, ada penjelasan error di variabel ini yg bisa di tampilin di snackbar
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success // success nya ada atau ga, kalo ada berhasil, kalo ngga berarti gagal
              ? 'Project deleted successfully.'
              : 'Failed to delete project: ${error ?? 'Unknown error'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final imageUrl = project.thumbnailUrl;
    final isControllerBusy = ref.watch(projectControllerProvider).isLoading;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 100,
              height: 100,
              child: imageUrl != null
                  ? CachedNetworkImage(
                      // kalo ada isinya (ada imagenya)
                      imageUrl: imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ColoredBox(
                        color: AppColors.soft,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, _, _) => const ColoredBox(
                        color: AppColors.soft,
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: AppColors.subtle,
                        ),
                      ),
                    )
                  : const ColoredBox(
                      // kalo ga ada imagenya
                      color: AppColors.soft,
                      child: Icon(
                        Icons.image_outlined,
                        size: 30,
                        color: AppColors.subtle,
                      ),
                    ),
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  project.projectName ?? 'Untitled Project',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AppColors.foreground,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  project.category ?? 'Uncategorized',
                                  // kalo ga ada category, maka Uncategorized
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.primaryDark,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                padding: const EdgeInsets.all(8),
                                constraints: const BoxConstraints(),
                                style: const ButtonStyle(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    CupertinoPageRoute(
                                      builder: (_) =>
                                          ProjectFormPage(project: project),
                                    ),
                                  );
                                },
                                icon: Icon(Icons.edit_outlined, size: 18),
                              ),

                              IconButton(
                                padding: const EdgeInsets.all(8),
                                constraints: const BoxConstraints(),
                                style: const ButtonStyle(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed:
                                    isControllerBusy ||
                                        _isConfirmingDelete ||
                                        _isDeleting
                                    ? null
                                    : _confirmDelete,
                                icon: _isDeleting
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.error,
                                        ),
                                      )
                                    : Icon(
                                        Icons.delete_outline,
                                        size: 18,
                                        color: AppColors.error,
                                      ),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      const SizedBox(height: 4),

                      Text(
                        project.description ?? 'Tidak ada deskripsi.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          height: 1.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(
                    width: double.infinity,
                    // double.infinity supaya ngikutin width parent
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            _formatProjectDate(project.startDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.subtle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),

                        Text(
                          '-',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColors.subtle,
                          ),
                        ),

                        const SizedBox(width: 4),

                        Flexible(
                          child: Text(
                            _formatProjectDate(project.finishedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.subtle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatProjectDate(String? value) {
    if (value == null || value.isEmpty) {
      return 'No date';
    }

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day/$month/$year';
  }
}
