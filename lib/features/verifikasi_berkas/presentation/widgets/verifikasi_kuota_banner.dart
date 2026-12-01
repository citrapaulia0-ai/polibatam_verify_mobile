import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// Banner informasi kuota (V4: Berkas Valid · Masuk Kuota, V5: Kuota penuh / Daftar Tunggu).
class VerifikasiKuotaBanner extends StatelessWidget {
  const VerifikasiKuotaBanner({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    if (pendaftar.statusBerkas == StatusBerkas.valid &&
        pendaftar.statusKuota == StatusKuota.masuk) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space12,
          vertical: AppSpacing.space12,
        ),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(color: AppColors.warningBorder, width: 1),
        ),
        child: Text(
          'Berkas Valid \u00b7 Masuk Kuota',
          style: AppTextStyles.labelCompact.copyWith(
            color: AppColors.warning,
          ),
        ),
      );
    }

    if (pendaftar.statusKuota == StatusKuota.daftarTunggu) {
      final terisi = pendaftar.kuotaTerisi ?? 30;
      final maksimal = pendaftar.kuotaMaksimal ?? 30;
      final urutan = pendaftar.urutanTunggu ?? 1;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.space12),
        decoration: BoxDecoration(
          color: AppColors.warningBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(color: AppColors.warningBorder, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kuota ${pendaftar.peminatan} penuh ($terisi/$maksimal) \u00b7 urutan tunggu $urutan',
              style: AppTextStyles.labelCompact.copyWith(
                color: AppColors.warning,
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              'Berkas tetap dapat diverifikasi. Peserta naik ke kuota otomatis bila ada slot kosong.',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.warning,
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}
