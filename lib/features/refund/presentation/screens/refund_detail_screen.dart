import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_alert_banner.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../../core/widgets/pv_empty_state.dart';
import '../../../../core/widgets/pv_list_item.dart';
import '../../domain/models/refund_application.dart';
import '../widgets/refund_confirmation_dialog.dart';

class RefundDetailScreen extends StatefulWidget {
  const RefundDetailScreen({super.key, required this.application});

  final RefundApplication application;

  @override
  State<RefundDetailScreen> createState() => _RefundDetailScreenState();
}

class _RefundDetailScreenState extends State<RefundDetailScreen> {
  bool _isPickingEvidence = false;

  RefundApplication get _application => widget.application;

  Future<void> _processRefund() async {
    final confirmed = await RefundConfirmationDialog.show(
      context,
      _application,
    );
    if (!mounted || confirmed != true) return;
    _showMessage('Refund berhasil diproses.');
  }

  Future<void> _pickEvidence() async {
    setState(() => _isPickingEvidence = true);
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: 'Pilih Bukti Transfer Refund',
        type: FileType.custom,
        allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (!mounted || files.isEmpty) return;

      final file = files.first;
      final path = file.path;
      if (path == null || path.isEmpty) {
        _showMessage('Berkas yang dipilih tidak dapat diakses di perangkat.');
        return;
      }

      final attached = _application.attachEvidence(
        path: path,
        name: file.name,
        size: file.lengthSync() ?? 0,
      );
      if (attached) {
        _showMessage('Bukti transfer berhasil diunggah.');
      } else {
        _showMessage('Bukti transfer tidak dapat ditambahkan pada status ini.');
      }
    } on PlatformException catch (error, stackTrace) {
      debugPrint('File picker refund gagal: $error\n$stackTrace');
      if (mounted) {
        _showMessage('Gagal membuka pemilih berkas. Silakan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isPickingEvidence = false);
    }
  }

  Future<void> _markRefunded() async {
    final confirmed = await RefundReturnConfirmationDialog.show(
      context,
      _application,
    );
    if (!mounted || confirmed != true) return;
    _showMessage('Dana refund berhasil ditandai dikembalikan.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _showEvidenceDetails() {
    final extension = _application.evidenceName?.split('.').last.toLowerCase();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bukti Transfer Refund', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              extension == 'pdf'
                  ? Icons.picture_as_pdf_outlined
                  : Icons.image_outlined,
              size: 36,
              color: AppColors.primary,
            ),
            const SizedBox(height: AppSpacing.space12),
            Text(
              _application.evidenceName ?? 'Nama berkas tidak tersedia',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              _formatFileSize(_application.evidenceSize),
              style: AppTextStyles.caption,
            ),
            if (_application.isPreviewEvidence) ...[
              const SizedBox(height: AppSpacing.space12),
              const Text(
                'Berkas contoh untuk pratinjau. Tidak ada file lokal yang dipilih.',
                style: AppTextStyles.caption,
              ),
            ],
          ],
        ),
        actions: [
          PvButton(
            label: 'Tutup',
            variant: PvButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _application,
      builder: (context, _) {
        final status = _application.status;
        final canMarkReturned =
            status == RefundStatus.diproses && _application.hasEvidence;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: PvAppBar(
            title: 'Detail Refund',
            subtitle: _application.registrationNumber,
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.space16),
            children: [
              _RefundParticipantCard(application: _application),
              const SizedBox(height: AppSpacing.space16),
              PvInfoCard(
                title: 'Data Pengajuan',
                items: [
                  PvKeyValueItem(
                    label: 'Kategori',
                    value: _application.category.label,
                  ),
                  PvKeyValueItem(
                    label: 'Tanggal pengajuan',
                    value: _application.submittedAt,
                  ),
                  PvKeyValueItem(
                    label: 'Dana dibayar',
                    value: formatRupiah(_application.amountPaid),
                  ),
                  PvKeyValueItem(
                    label: 'Biaya formulir',
                    value: formatRupiah(_application.formFee),
                  ),
                  PvKeyValueItem(
                    label: 'Nominal refund',
                    value: formatRupiah(_application.refundAmount),
                    valueColor: AppColors.primary,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space16),
              PvInfoCard(
                title: 'Rekening Penerima',
                items: [
                  PvKeyValueItem(
                    label: 'Nama bank',
                    value: _application.bankName,
                  ),
                  PvKeyValueItem(
                    label: 'Nomor rekening',
                    value: _application.accountNumber,
                  ),
                  PvKeyValueItem(
                    label: 'Atas nama',
                    value: _application.accountHolder,
                  ),
                ],
              ),
              if (status != RefundStatus.diajukan) ...[
                const SizedBox(height: AppSpacing.space16),
                _EvidenceSection(
                  application: _application,
                  isPicking: _isPickingEvidence,
                  onPick: _pickEvidence,
                  onView: _showEvidenceDetails,
                ),
              ],
              if (status == RefundStatus.danaDikembalikan) ...[
                const SizedBox(height: AppSpacing.space16),
                PvAlertBanner(
                  title: 'Refund selesai',
                  message:
                      '${formatRupiah(_application.refundAmount)} '
                      'dikembalikan ke rekening penerima.',
                  type: PvAlertType.success,
                ),
              ],
              const SizedBox(height: AppSpacing.space16),
              _RefundHistorySection(activities: _application.activities),
              const SizedBox(height: AppSpacing.space16),
            ],
          ),
          bottomNavigationBar: status == RefundStatus.danaDikembalikan
              ? null
              : SafeArea(
                  top: false,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.space16),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      border: Border(top: BorderSide(color: AppColors.border)),
                    ),
                    child: PvButton(
                      label: status == RefundStatus.diajukan
                          ? 'Proses Refund'
                          : 'Tandai Dana Dikembalikan',
                      icon: status == RefundStatus.diajukan
                          ? Icons.sync_alt_rounded
                          : Icons.check_circle_outline_rounded,
                      isFullWidth: true,
                      onPressed: status == RefundStatus.diajukan
                          ? _processRefund
                          : canMarkReturned
                          ? _markRefunded
                          : null,
                    ),
                  ),
                ),
        );
      },
    );
  }
}

class _RefundParticipantCard extends StatelessWidget {
  const _RefundParticipantCard({required this.application});

  final RefundApplication application;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  application.name,
                  style: AppTextStyles.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              PvBadge(
                label: application.status.label,
                variant: _statusBadgeVariant(application.status),
                compact: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(application.registrationNumber, style: AppTextStyles.bodyMuted),
          Text(application.program, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _EvidenceSection extends StatelessWidget {
  const _EvidenceSection({
    required this.application,
    required this.isPicking,
    required this.onPick,
    required this.onView,
  });

  final RefundApplication application;
  final bool isPicking;
  final VoidCallback onPick;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Bukti Transfer Refund', style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.space8),
        PvCard(
          child: application.hasEvidence
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PvListItem(
                      title: application.evidenceName ?? 'Bukti transfer',
                      subtitle: _formatFileSize(application.evidenceSize),
                      badge: PvBadge(
                        label: application.isPreviewEvidence
                            ? 'Contoh preview'
                            : 'Terunggah',
                        variant: application.isPreviewEvidence
                            ? PvBadgeVariant.neutral
                            : PvBadgeVariant.approved,
                        compact: true,
                      ),
                      leading: const Icon(
                        Icons.insert_drive_file_outlined,
                        color: AppColors.primary,
                      ),
                      onTap: onView,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    if (application.isPreviewEvidence)
                      const Text(
                        'Berkas contoh preview; unggah bukti asli pada alur refund.',
                        style: AppTextStyles.caption,
                      )
                    else
                      const PvAlertBanner(
                        message: 'Bukti transfer berhasil diunggah.',
                        type: PvAlertType.success,
                      ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const PvEmptyState(
                      title: 'Belum ada bukti transfer',
                      subtitle:
                          'Unggah bukti transfer sebelum menyelesaikan refund.',
                      compact: true,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    Text(
                      'Format yang diperbolehkan: PDF, JPG, JPEG, PNG',
                      style: AppTextStyles.caption,
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    PvButton(
                      label: 'Unggah Bukti Transfer',
                      icon: Icons.upload_file_rounded,
                      variant: PvButtonVariant.secondary,
                      isLoading: isPicking,
                      onPressed: isPicking ? null : onPick,
                      isFullWidth: true,
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

class _RefundHistorySection extends StatelessWidget {
  const _RefundHistorySection({required this.activities});

  final List<RefundActivity> activities;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Refund', style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.space8),
        if (activities.isEmpty)
          const PvCard(
            child: PvEmptyState(
              title: 'Belum ada riwayat',
              subtitle: 'Aktivitas refund akan tercatat di sini.',
              compact: true,
            ),
          )
        else
          PvCard(
            child: Column(
              children: [
                for (var index = 0; index < activities.length; index++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        index == activities.length - 1
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_checked_rounded,
                        size: 18,
                        color: index == activities.length - 1
                            ? AppColors.success
                            : AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              activities[index].description,
                              style: AppTextStyles.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              activities[index].timestamp,
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (index < activities.length - 1)
                    const Padding(
                      padding: EdgeInsets.only(
                        left: 8,
                        top: AppSpacing.space4,
                        bottom: AppSpacing.space4,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: SizedBox(
                          height: AppSpacing.space12,
                          child: VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: AppColors.borderStrong,
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

PvBadgeVariant _statusBadgeVariant(RefundStatus status) => switch (status) {
  RefundStatus.diajukan => PvBadgeVariant.pending,
  RefundStatus.diproses => PvBadgeVariant.info,
  RefundStatus.danaDikembalikan => PvBadgeVariant.approved,
};

String _formatFileSize(int? size) {
  if (size == null || size <= 0) return 'Ukuran file tidak tersedia';
  if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
  return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
}
