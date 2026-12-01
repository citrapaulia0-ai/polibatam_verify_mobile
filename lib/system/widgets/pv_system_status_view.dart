import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/pv_button.dart';

/// Tata letak standar untuk halaman status/kondisi sistem (403, 404, 409, Offline).
class PvSystemStatusView extends StatelessWidget {
  const PvSystemStatusView({
    super.key,
    required this.badgeText,
    required this.title,
    required this.description,
    required this.primaryLabel,
    required this.secondaryLabel,
    this.badgeFontSize = 32,
    this.onPrimaryPressed,
    this.onSecondaryPressed,
  });

  final String badgeText;
  final String title;
  final String description;
  final String primaryLabel;
  final String secondaryLabel;
  final double badgeFontSize;
  final VoidCallback? onPrimaryPressed;
  final VoidCallback? onSecondaryPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space20,
              vertical: AppSpacing.space24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.contentWidth,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 112,
                    height: 112,
                    child: CustomPaint(
                      painter: const _DashedCirclePainter(),
                      child: Center(
                        child: Text(
                          badgeText,
                          style: AppTextStyles.display.copyWith(
                            fontSize: badgeFontSize,
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  Text(
                    title,
                    style: AppTextStyles.heading,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    description,
                    style: AppTextStyles.bodyMuted,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space24),
                  PvButton(
                    label: primaryLabel,
                    variant: PvButtonVariant.primary,
                    size: PvButtonSize.large,
                    isFullWidth: true,
                    onPressed:
                        onPrimaryPressed ?? () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  PvButton(
                    label: secondaryLabel,
                    variant: PvButtonVariant.secondary,
                    size: PvButtonSize.large,
                    isFullWidth: true,
                    onPressed:
                        onSecondaryPressed ?? () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 2;

    final fillPaint = Paint()
      ..color = AppColors.surfaceSubtle
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, fillPaint);

    final dashPaint = Paint()
      ..color = AppColors.borderStrong
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    const dashCount = 36;
    const step = (2 * math.pi) / dashCount;
    const dashSweep = step * 0.55;
    final rect = Rect.fromCircle(center: center, radius: radius);

    for (var i = 0; i < dashCount; i++) {
      canvas.drawArc(rect, i * step, dashSweep, false, dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
