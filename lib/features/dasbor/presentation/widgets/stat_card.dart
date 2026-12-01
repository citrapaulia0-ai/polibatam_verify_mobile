import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_card.dart';

/// D2 · Kartu statistik grid 2x2 pada Dashboard dengan opsi aksi "Buka ›".
class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    this.iconColor = AppColors.textSecondary,
    this.highlighted = false,
    this.actionLabel,
    this.onTap,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color iconColor;
  final bool highlighted;
  final String? actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      onTap: onTap,
      backgroundColor: highlighted ? AppColors.primaryTint : AppColors.surface,
      borderColor: highlighted ? AppColors.borderStrong : AppColors.border,
      padding: const EdgeInsets.all(AppSpacing.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: AppSpacing.space12),
          Text(value, style: AppTextStyles.statNumber),
          const SizedBox(height: AppSpacing.space4),
          Text(
            label,
            style: AppTextStyles.bodyMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: AppSpacing.space4),
            Text(
              actionLabel!,
              style: AppTextStyles.labelCompact.copyWith(
                color: highlighted ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
          ] else
            const SizedBox(height: AppSpacing.space16),
        ],
      ),
    );
  }
}
