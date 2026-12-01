import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/pendaftar.dart';

/// T3 · Dialog Konfirmasi Selesaikan Verifikasi versi Tolak / Perlu Revisi.
class KonfirmasiTolakDialog extends StatelessWidget {
  const KonfirmasiTolakDialog({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  static Future<bool> show(BuildContext context, Pendaftar pendaftar) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (_) => KonfirmasiTolakDialog(pendaftar: pendaftar),
    );
    return result ?? false;
  }

  String _buildSummaryText() {
    final ringkasanHasil = pendaftar.dokumen
        .map((doc) => '${doc.kode} ${doc.status.label}')
        .join(' \u00b7 ');
    final ditolak = pendaftar.dokumen
        .where((doc) => doc.status == StatusDokumen.ditolak)
        .map((doc) => doc.kode)
        .join(', ');
    final target = ditolak.isEmpty ? 'dokumen terkait' : ditolak;

    return 'Hasil: $ringkasanHasil \u2192 status berkas Perlu Revisi. Peserta diminta mengunggah ulang $target.';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.space24),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Selesaikan Verifikasi',
              style: AppTextStyles.title,
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              _buildSummaryText(),
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: AppSpacing.space20),
            Row(
              children: [
                Expanded(
                  child: PvButton(
                    label: 'Batal',
                    variant: PvButtonVariant.secondary,
                    size: PvButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(false),
                  ),
                ),
                const SizedBox(width: AppSpacing.space12),
                Expanded(
                  child: PvButton(
                    label: 'Selesaikan',
                    variant: PvButtonVariant.danger,
                    size: PvButtonSize.medium,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
