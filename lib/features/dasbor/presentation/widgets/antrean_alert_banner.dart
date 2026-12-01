import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_alert_banner.dart';

/// D2 · Banner peringatan antrean verifikasi pada Dashboard.
class AntreanAlertBanner extends StatelessWidget {
  const AntreanAlertBanner({
    super.key,
    this.title = '12 pembayaran menunggu verifikasi',
    this.message = 'Ketuk untuk membuka daftar \u203a',
    this.onTap,
  });

  final String title;
  final String message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PvAlertBanner(
      title: title,
      message: message,
      type: PvAlertType.warning,
      icon: Icons.schedule_rounded,
      onTap: onTap,
    );
  }
}
