import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/projects/presentation/providers/projects_provider.dart';
import 'package:portfolio_mobile/features/projects/data/models/project.dart';

class ProjectsPage extends ConsumerWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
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

class _ProjectCard extends StatelessWidget {
  final Project project;

  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final imageUrl = project.thumbnailUrl;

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
        crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text(
                            project.projectName ?? 'Untitled Project',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              color: AppColors.foreground,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.more_vert_rounded, size: 18),
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        project.category ?? 'Uncategorized',
                        // kalo ga ada category, maka Uncategorized
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        project.description ?? 'Tidak ada deskripsi.',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),

                  Text(
                    _formatProjectDate(project.startDate),
                    style: const TextStyle(
                      fontSize: 10,
                      color: AppColors.subtle,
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
      return 'Tanggal belum diisi';
    }

    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year;

    return '$day/$month/$year';
  }
}
