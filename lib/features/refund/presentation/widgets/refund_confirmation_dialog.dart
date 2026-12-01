import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/refund_application.dart';

class RefundConfirmationDialog extends StatelessWidget {
  const RefundConfirmationDialog({super.key, required this.application});

  final RefundApplication application;

  static Future<bool?> show(
    BuildContext context,
    RefundApplication application,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (_) => RefundConfirmationDialog(application: application),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: const Text('Proses Refund?', style: AppTextStyles.title),
      content: Text(
        'Status pengajuan ${application.name} diubah menjadi Diproses. '
        'Transfer dana sebesar ${formatRupiah(application.refundAmount)} '
        'kepada penerima.',
        style: AppTextStyles.body,
      ),
      actions: [
        PvButton(
          label: 'Batal',
          variant: PvButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        PvButton(
          label: 'Konfirmasi',
          onPressed: () {
            Navigator.of(context).pop(application.startProcessing());
          },
        ),
      ],
    );
  }
}

class RefundReturnConfirmationDialog extends StatelessWidget {
  const RefundReturnConfirmationDialog({super.key, required this.application});

  final RefundApplication application;

  static Future<bool?> show(
    BuildContext context,
    RefundApplication application,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (_) => RefundReturnConfirmationDialog(application: application),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      title: const Text(
        'Tandai Dana Dikembalikan?',
        style: AppTextStyles.title,
      ),
      content: Text(
        'Pastikan dana sebesar ${formatRupiah(application.refundAmount)} '
        'sudah dikirim kepada ${application.accountHolder}.',
        style: AppTextStyles.body,
      ),
      actions: [
        PvButton(
          label: 'Batal',
          variant: PvButtonVariant.secondary,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        PvButton(
          label: 'Konfirmasi',
          onPressed: () =>
              Navigator.of(context).pop(application.markAsRefunded()),
        ),
      ],
    );
  }
}
