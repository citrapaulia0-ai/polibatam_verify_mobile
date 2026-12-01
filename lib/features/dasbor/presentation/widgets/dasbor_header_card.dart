import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_app_bar.dart';

/// D2 · Kartu header sapaan biru tua dengan garis aksen cyan pada Dashboard.
class DasborHeaderCard extends StatelessWidget {
  const DasborHeaderCard({
    super.key,
    this.nama = 'Budi Santoso',
    this.subtitle = 'Admin Keuangan \u00b7 18 Nov 2026',
  });

  final String nama;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return PvGreetingHeader(
      greeting: 'Halo, $nama',
      subtitle: subtitle,
    );
  }
}
