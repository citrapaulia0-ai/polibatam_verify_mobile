import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Indikator progres antrean pendaftar pada header Fast Verify (FV2, FV7, FV8).
class FastVerifyProgressBar extends StatelessWidget {
  const FastVerifyProgressBar({
    super.key,
    required this.currentNumber,
    required this.totalCount,
    this.categoryLabel = 'Berkas',
  });

  final int currentNumber;
  final int totalCount;
  final String categoryLabel;

  @override
  Widget build(BuildContext context) {
    final safeTotal = totalCount <= 0 ? 1 : totalCount;
    final clampedCurrent = currentNumber.clamp(1, safeTotal);
    final progress = clampedCurrent / safeTotal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              '$clampedCurrent dari $safeTotal menunggu',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              categoryLabel,
              style: AppTextStyles.caption,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.space8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.space4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: AppSpacing.space4,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
      ],
    );
  }
}
