import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio_mobile/app/theme/app_colors.dart';
import 'package:portfolio_mobile/features/certificates/data/models/certificate.dart';
import 'package:portfolio_mobile/features/certificates/presentation/pages/certificate_form_page.dart';
import 'package:portfolio_mobile/features/certificates/presentation/providers/certificates_controller.dart';
import 'package:portfolio_mobile/features/certificates/presentation/providers/certificates_provider.dart';

class CertificatesPage extends ConsumerWidget {
  const CertificatesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final certificates = ref.watch(certificatesProvider);
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context, const Certificate(id: '')),
        backgroundColor: AppColors.foreground,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Certificate'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Certificates',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: certificates.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Could not load certificates.'),
                        TextButton(
                          onPressed: () => ref.invalidate(certificatesProvider),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                  data: (items) => RefreshIndicator(
                    onRefresh: () async =>
                        ref.refresh(certificatesProvider.future),
                    child: items.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 150),
                              Icon(
                                Icons.workspace_premium_outlined,
                                size: 48,
                                color: AppColors.subtle,
                              ),
                              SizedBox(height: 12),
                              Center(child: Text('No certificates yet.')),
                            ],
                          )
                        : ListView.separated(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(bottom: 100),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) => _CertificateCard(
                              certificate: items[index],
                              onEdit: () => _openForm(context, items[index]),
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
  }

  Future<void> _openForm(BuildContext context, Certificate certificate) async {
    final saved = await Navigator.of(context).push<bool>(
      CupertinoPageRoute(
        builder: (_) => CertificateFormPage(
          certificate: certificate.id.isEmpty ? null : certificate,
        ),
      ),
    );
    if (saved == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            certificate.id.isEmpty
                ? 'Certificate created successfully.'
                : 'Certificate updated successfully.',
          ),
        ),
      );
    }
  }
}

class _CertificateCard extends ConsumerStatefulWidget {
  const _CertificateCard({required this.certificate, required this.onEdit});

  final Certificate certificate;
  final VoidCallback onEdit;

  @override
  ConsumerState<_CertificateCard> createState() => _CertificateCardState();
}

class _CertificateCardState extends ConsumerState<_CertificateCard> {
  bool _confirming = false;
  bool _deleting = false;

  Future<void> _delete() async {
    if (_confirming || _deleting) return;
    setState(() => _confirming = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Certificate?'),
        content: Text(
          'Delete “${widget.certificate.certificateName ?? 'Untitled certificate'}”? This cannot be undone.',
        ),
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
    if (!mounted) return;
    setState(() => _confirming = false);
    if (confirmed != true) return;
    setState(() => _deleting = true);
    final success = await ref
        .read(certificatesControllerProvider.notifier)
        .delete(widget.certificate.id);
    if (!mounted) return;
    setState(() => _deleting = false);
    final error = ref.read(certificatesControllerProvider).error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? 'Certificate deleted successfully.'
              : 'Certificate deletion failed: ${error ?? 'Unknown error'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final certificate = widget.certificate;
    CertificateImage? image;
    for (final certificateImage in certificate.images) {
      if (certificateImage.imageUrl?.isNotEmpty == true) {
        image = certificateImage;
        break;
      }
    }
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 76,
              height: 76,
              child: image?.imageUrl == null
                  ? const ColoredBox(
                      color: AppColors.soft,
                      child: Icon(Icons.workspace_premium_outlined),
                    )
                  : CachedNetworkImage(
                      imageUrl: image!.imageUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => const ColoredBox(
                        color: AppColors.soft,
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (_, _, _) => const ColoredBox(
                        color: AppColors.soft,
                        child: Icon(Icons.broken_image_outlined),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  certificate.certificateName ?? 'Untitled certificate',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  certificate.certificateAuthority ??
                      certificate.category ??
                      'No issuer',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                if (certificate.dateObtained != null)
                  Text(
                    '${certificate.dateObtained!.day.toString().padLeft(2, '0')}/${certificate.dateObtained!.month.toString().padLeft(2, '0')}/${certificate.dateObtained!.year}',
                    style: const TextStyle(
                      color: AppColors.subtle,
                      fontSize: 11,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: _deleting ? null : widget.onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: _deleting || _confirming ? null : _delete,
            icon: _deleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.delete_outline, color: AppColors.error),
          ),
        ],
      ),
    );
  }
}
