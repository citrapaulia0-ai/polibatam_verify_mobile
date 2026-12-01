import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_button.dart';
import '../../domain/models/pendaftar.dart';
import '../widgets/verifikasi_data_formulir_card.dart';
import '../widgets/verifikasi_dokumen_section.dart';
import '../widgets/verifikasi_header_card.dart';
import '../widgets/verifikasi_konfirmasi_dialog.dart';
import '../widgets/verifikasi_kuota_banner.dart';
import '../widgets/verifikasi_riwayat_section.dart';
import '../widgets/verifikasi_status_kuota_row.dart';
import 'zoom_dokumen_screen.dart';

/// V1, V3, V4, V5 · Halaman Verifikasi Berkas pendaftar.
class VerifikasiBerkasScreen extends StatefulWidget {
  const VerifikasiBerkasScreen({
    super.key,
    required this.pendaftar,
    this.showSavedSnackbarOnOpen = false,
  });

  final Pendaftar pendaftar;
  final bool showSavedSnackbarOnOpen;

  @override
  State<VerifikasiBerkasScreen> createState() => _VerifikasiBerkasScreenState();
}

class _VerifikasiBerkasScreenState extends State<VerifikasiBerkasScreen> {
  late Pendaftar _pendaftar;

  @override
  void initState() {
    super.initState();
    _pendaftar = widget.pendaftar;
    if (widget.showSavedSnackbarOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showSavedSnackbar();
      });
    }
  }

  void _showSavedSnackbar() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.successBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          side: const BorderSide(color: AppColors.successBorder, width: 1),
        ),
        content: Row(
          children: [
            const Icon(
              Icons.check_rounded,
              size: 16,
              color: AppColors.success,
            ),
            const SizedBox(width: AppSpacing.space8),
            Text(
              'Keputusan tersimpan',
              style: AppTextStyles.labelCompact.copyWith(
                color: AppColors.success,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openZoomDokumen(int index) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ZoomDokumenScreen(
          pendaftar: _pendaftar,
          initialIndex: index,
        ),
      ),
    );
  }

  Future<void> _handleSelesaikan() async {
    final confirmed =
        await VerifikasiKonfirmasiDialog.show(context, _pendaftar);
    if (!confirmed || !mounted) return;

    final updatedDocs = _pendaftar.dokumen
        .map((doc) => doc.copyWith(status: StatusDokumen.valid))
        .toList();

    setState(() {
      final isWaitingList = _pendaftar.statusKuota == StatusKuota.daftarTunggu;
      _pendaftar = _pendaftar.copyWith(
        statusBerkas: StatusBerkas.valid,
        statusKuota: isWaitingList ? StatusKuota.daftarTunggu : StatusKuota.masuk,
        kuotaLabel: isWaitingList ? 'Daftar Tunggu' : 'Masuk',
        dokumen: updatedDocs,
        riwayatWaktu: 'Disetujui \u00b7 19 Nov 2026 10:42',
        riwayatDeskripsi: isWaitingList
            ? 'Berkas Valid (${updatedDocs.length}/${updatedDocs.length} dokumen) \u00b7 Daftar Tunggu'
            : 'Berkas Valid (${updatedDocs.length}/${updatedDocs.length} dokumen) \u00b7 Masuk Kuota',
      );
    });

    _showSavedSnackbar();
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _pendaftar.statusBerkas == StatusBerkas.valid;
    final isDaftarTunggu = _pendaftar.statusKuota == StatusKuota.daftarTunggu;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Verifikasi Berkas'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VerifikasiHeaderCard(
                nama: _pendaftar.nama,
                noPendaftaran: _pendaftar.noPendaftaran,
                peminatan: _pendaftar.peminatan,
              ),
              const SizedBox(height: AppSpacing.space12),
              VerifikasiStatusKuotaRow(pendaftar: _pendaftar),
              if (isDaftarTunggu) ...[
                const SizedBox(height: AppSpacing.space12),
                VerifikasiKuotaBanner(pendaftar: _pendaftar),
              ],
              const SizedBox(height: AppSpacing.space16),
              VerifikasiDataFormulirCard(pendaftar: _pendaftar),
              const SizedBox(height: AppSpacing.space16),
              VerifikasiDokumenSection(
                pendaftar: _pendaftar,
                showStatusInline: !isValid && !isDaftarTunggu,
                onTapDokumen: _openZoomDokumen,
              ),
              if (isValid && !isDaftarTunggu) ...[
                const SizedBox(height: AppSpacing.space12),
                VerifikasiKuotaBanner(pendaftar: _pendaftar),
              ],
              const SizedBox(height: AppSpacing.space16),
              VerifikasiRiwayatSection(pendaftar: _pendaftar),
              if (!isValid) ...[
                const SizedBox(height: AppSpacing.space20),
                PvButton(
                  label: 'Selesaikan verifikasi',
                  variant: PvButtonVariant.primary,
                  size: PvButtonSize.large,
                  isFullWidth: true,
                  onPressed: _handleSelesaikan,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
