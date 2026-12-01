import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// T4 · Banner merah penanda status Berkas Perlu Revisi.
class BerkasPerluRevisiBanner extends StatelessWidget {
  const BerkasPerluRevisiBanner({
    super.key,
    this.label = 'Berkas Perlu Revisi',
  });

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: AppColors.dangerBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: AppColors.dangerBorder, width: 1),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelCompact.copyWith(
          color: AppColors.danger,
        ),
      ),
    );
  }
}
