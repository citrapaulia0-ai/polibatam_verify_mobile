import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Teks petunjuk arah geser di bawah kartu Fast Verify (FV2).
class SwipeHintBar extends StatelessWidget {
  const SwipeHintBar({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: Text(
            '\u2039 Geser kiri: Tolak dokumen',
            style: AppTextStyles.micro,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: AppSpacing.space8),
        Expanded(
          child: Text(
            'Geser kanan: Valid \u203a',
            style: AppTextStyles.micro,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
