import 'package:flutter/material.dart';

import '../../../penampil_berkas/penampil_berkas.dart';
import '../../domain/models/pendaftar.dart';

/// Aksi verifikasi dokumen dari layar [ZoomDokumenScreen].
typedef ZoomDokumenAction = PenampilBerkasAction;

/// Hasil aksi verifikasi dokumen yang dikembalikan oleh [ZoomDokumenScreen].
typedef ZoomDokumenResult = PenampilBerkasResult;

/// V2 · Zoom Dokumen — menggunakan ulang [PenampilBerkasScreen].
class ZoomDokumenScreen extends StatelessWidget {
  const ZoomDokumenScreen({
    super.key,
    required this.pendaftar,
    this.initialIndex = 0,
    this.showVerificationActions,
  });

  final Pendaftar pendaftar;
  final int initialIndex;
  final bool? showVerificationActions;

  @override
  Widget build(BuildContext context) {
    return PenampilBerkasScreen(
      pendaftar: pendaftar,
      initialIndex: initialIndex,
      showVerificationActions: showVerificationActions,
    );
  }
}
