import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// Kartu header identitas pendaftar pada Verifikasi Pembayaran (VK1–VK6).
class PendaftarHeaderCard extends StatelessWidget {
  const PendaftarHeaderCard({
    super.key,
    required this.nama,
    required this.subtitle,
  });

  final String nama;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(nama, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.space4),
          Text(subtitle, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
