import 'package:flutter/material.dart';

import '../../../../core/widgets/pv_card.dart';
import '../../domain/models/pendaftar.dart';

/// Kartu informasi Data Formulir pendaftar.
class VerifikasiDataFormulirCard extends StatelessWidget {
  const VerifikasiDataFormulirCard({
    super.key,
    required this.pendaftar,
  });

  final Pendaftar pendaftar;

  @override
  Widget build(BuildContext context) {
    return PvInfoCard(
      title: 'Data Formulir',
      items: [
        PvKeyValueItem(label: 'Nama sesuai KTP', value: pendaftar.nama),
        PvKeyValueItem(label: 'NIK', value: pendaftar.nik),
        PvKeyValueItem(label: 'Tanggal lahir', value: pendaftar.tanggalLahir),
        PvKeyValueItem(label: 'Asal sekolah', value: pendaftar.asalSekolah),
      ],
    );
  }
}
