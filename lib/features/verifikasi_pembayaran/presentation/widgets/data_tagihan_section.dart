import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../domain/models/tagihan_pembayaran.dart';

/// VK1–VK6 · Kartu rincian Data Tagihan pembayaran.
class DataTagihanSection extends StatelessWidget {
  const DataTagihanSection({
    super.key,
    required this.tagihan,
  });

  final TagihanPembayaran tagihan;

  @override
  Widget build(BuildContext context) {
    return PvInfoCard(
      title: 'Data Tagihan',
      items: [
        PvKeyValueItem(label: 'Keperluan', value: tagihan.keperluan),
        PvKeyValueItem(
          label: 'Nominal',
          value: tagihan.nominalCocokText,
          valueColor: AppColors.success,
        ),
        PvKeyValueItem(label: 'Rekening tujuan', value: tagihan.rekeningTujuan),
        PvKeyValueItem(label: 'Kode referensi', value: tagihan.kodeReferensi),
        PvKeyValueItem(label: 'Nama pengirim', value: tagihan.namaPengirim),
      ],
    );
  }
}
