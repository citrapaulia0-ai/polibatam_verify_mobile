import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_button.dart';
import '../../../auth/presentation/screens/login_screen.dart';
import '../../../auth/presentation/screens/logout_dialog.dart';

/// R1 · Tombol Logout lebar yang memicu [LogoutDialog] dari modul auth.
class LogoutButton extends StatelessWidget {
  const LogoutButton({
    super.key,
    this.onLoggedOut,
  });

  final VoidCallback? onLoggedOut;

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await LogoutDialog.show(context);
    if (confirmed != true || !context.mounted) return;

    if (onLoggedOut != null) {
      onLoggedOut!();
      return;
    }

    await Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(showLogoutBanner: true),
      ),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PvButton(
      label: 'Logout',
      variant: PvButtonVariant.danger,
      size: PvButtonSize.large,
      isFullWidth: true,
      onPressed: () => _handleLogout(context),
    );
  }
}
