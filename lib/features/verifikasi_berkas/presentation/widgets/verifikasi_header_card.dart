import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// Kartu header identitas pendaftar pada halaman Verifikasi Berkas.
class VerifikasiHeaderCard extends StatelessWidget {
  const VerifikasiHeaderCard({
    super.key,
    required this.nama,
    required this.noPendaftaran,
    required this.peminatan,
  });

  final String nama;
  final String noPendaftaran;
  final String peminatan;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nama, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.space4),
          Text(
            'No. Pendaftaran $noPendaftaran · $peminatan',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }
}
