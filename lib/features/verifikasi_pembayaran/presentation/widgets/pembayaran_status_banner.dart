import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// VK4, VK6 & Tolak · Banner status hasil keputusan pembayaran (hijau Lunas / merah Ditolak).
class PembayaranStatusBanner extends StatelessWidget {
  const PembayaranStatusBanner({
    super.key,
    required this.message,
    this.isRejected = false,
  });

  final String message;
  final bool isRejected;

  @override
  Widget build(BuildContext context) {
    final bgColor = isRejected ? AppColors.dangerBg : AppColors.successBg;
    final borderColor =
        isRejected ? AppColors.dangerBorder : AppColors.successBorder;
    final textColor = isRejected ? AppColors.danger : AppColors.success;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space12,
        vertical: AppSpacing.space12,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        message,
        style: AppTextStyles.labelCompact.copyWith(color: textColor),
      ),
    );
  }
}
