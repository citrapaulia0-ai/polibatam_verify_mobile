import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';

/// FV7 & FV8 · Snackbar konfirmasi perpindahan pendaftar dengan aksi URUNGKAN.
abstract final class UndoSnackbar {
  static void show(
    BuildContext context, {
    required Pendaftar pendaftar,
    required VoidCallback onUndo,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final adaPenolakan = pendaftar.adaDokumenDitolak;
    final totalDokumen = pendaftar.dokumen.length;
    final validCount = pendaftar.jumlahDokumenValid;

    final message = adaPenolakan
        ? '${pendaftar.nama}: berkas Perlu Revisi'
        : '${pendaftar.nama}: $validCount/$totalDokumen Valid \u00b7 berkas Valid';

    final backgroundColor =
        adaPenolakan ? AppColors.danger : AppColors.primary;
    final actionColor =
        adaPenolakan ? AppColors.surface : AppColors.accentCyan;

    messenger.showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        ),
        content: Row(
          children: [
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space12),
            InkWell(
              onTap: () {
                messenger.hideCurrentSnackBar();
                onUndo();
              },
              borderRadius: BorderRadius.circular(AppSpacing.space4),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space8,
                  vertical: AppSpacing.space4,
                ),
                child: Text(
                  'URUNGKAN',
                  style: AppTextStyles.labelCompact.copyWith(
                    color: actionColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
