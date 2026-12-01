import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_button.dart';

/// D2 · Tombol penuh Fast Verify pada Dashboard.
class FastVerifyButton extends StatelessWidget {
  const FastVerifyButton({
    super.key,
    required this.onPressed,
    this.label = 'Fast Verify',
  });

  final VoidCallback onPressed;
  final String label;

  @override
  Widget build(BuildContext context) {
    return PvButton(
      label: label,
      icon: Icons.bolt_rounded,
      variant: PvButtonVariant.primary,
      size: PvButtonSize.large,
      isFullWidth: true,
      onPressed: onPressed,
    );
  }
}
