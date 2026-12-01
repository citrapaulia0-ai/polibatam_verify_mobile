// HM-36
import 'package:flutter/material.dart';

import 'pv_system_status_view.dart';

/// C3 · Akses Ditolak 403 — muncul ketika peran akun tidak memiliki izin.
class AksesDitolakScreen extends StatelessWidget {
  const AksesDitolakScreen({
    super.key,
    this.onBackToDashboard,
    this.onLogout,
  });

  final VoidCallback? onBackToDashboard;
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    return PvSystemStatusView(
      badgeText: '403',
      title: 'Akses Ditolak',
      description:
          'Akun Anda tidak memiliki izin untuk halaman ini. Aplikasi mobile hanya untuk Admin SILAU dan Admin Keuangan.',
      primaryLabel: 'Kembali ke Dashboard',
      secondaryLabel: 'Keluar',
      onPrimaryPressed: onBackToDashboard,
      onSecondaryPressed: onLogout,
    );
  }
}
