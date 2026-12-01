import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// Bagian Riwayat Keputusan pada halaman Verifikasi Berkas.
class VerifikasiRiwayatSection extends StatelessWidget {
  const VerifikasiRiwayatSection({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    final isValid = pendaftar.statusBerkas == StatusBerkas.valid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Riwayat Keputusan', style: AppTextStyles.title),
        const SizedBox(height: AppSpacing.space8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.schedule_rounded,
                size: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            Expanded(
              child: isValid
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pendaftar.riwayatWaktu ??
                              'Disetujui \u00b7 19 Nov 2026 10:42',
                          style: AppTextStyles.caption,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pendaftar.riwayatDeskripsi ??
                              'Berkas Valid (${pendaftar.jumlahDokumenValid}/${pendaftar.dokumen.length} dokumen) \u00b7 Masuk Kuota',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      '${pendaftar.jumlahDokumenDiputuskan} dari ${pendaftar.dokumen.length} dokumen diputuskan',
                      style: AppTextStyles.caption,
                    ),
            ),
          ],
        ),
      ],
    );
  }
}
