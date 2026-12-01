import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../penampil_berkas/penampil_berkas.dart';
import '../../../verifikasi_berkas/domain/models/pendaftar.dart';
import '../../../verifikasi_berkas/presentation/widgets/tolak_dokumen_sheet.dart';
import '../../data/fast_verify_dummy_data.dart';
import '../widgets/fast_verify_action_bar.dart';
import '../widgets/fast_verify_petunjuk_dialog.dart';
import '../widgets/fast_verify_progress_bar.dart';
import '../widgets/pendaftar_swipe_card.dart';
import '../widgets/ringkasan_pendaftar_dialog.dart';
import '../widgets/swipe_hint_bar.dart';
import '../widgets/undo_snackbar.dart';
import 'fast_verify_selesai_screen.dart';

class _FastVerifyHistoryEntry {
  const _FastVerifyHistoryEntry({
    required this.pendaftarIndex,
    required this.pendaftarSnapshot,
    required this.wasValid,
  });

  final int pendaftarIndex;
  final Pendaftar pendaftarSnapshot;
  final bool wasValid;
}

/// FV1–FV11 · Layar utama Fast Verify Berkas berbasis geser kartu dokumen.
class FastVerifyScreen extends StatefulWidget {
  const FastVerifyScreen({
    super.key,
    this.initialQueue,
    this.showGuideOnOpen = true,
    this.onKembaliDashboard,
    this.onLihatPendaftaran,
  });

  final List<Pendaftar>? initialQueue;
  final bool showGuideOnOpen;
  final VoidCallback? onKembaliDashboard;
  final VoidCallback? onLihatPendaftaran;

  @override
  State<FastVerifyScreen> createState() => _FastVerifyScreenState();
}

class _FastVerifyScreenState extends State<FastVerifyScreen> {
  late final List<Pendaftar> _queue;
  final List<_FastVerifyHistoryEntry> _history = [];

  int _currentPendaftarIndex = 0;
  int _activeDocIndex = 0;
  int _validCount = 0;
  int _perluRevisiCount = 0;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _queue = widget.initialQueue != null
        ? List<Pendaftar>.from(widget.initialQueue!)
        : FastVerifyDummyData.buildAntrean();

    if (widget.showGuideOnOpen && _queue.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          FastVerifyPetunjukDialog.show(context);
        }
      });
    }
  }

  Pendaftar get _currentPendaftar => _queue[_currentPendaftarIndex];

  Future<void> _handleValidCurrentDoc() async {
    if (_isProcessing || _queue.isEmpty) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _isProcessing = true);

    try {
      final updatedDocs = List<DokumenPendaftar>.from(_currentPendaftar.dokumen);
      updatedDocs[_activeDocIndex] = updatedDocs[_activeDocIndex].copyWith(
        status: StatusDokumen.valid,
        alasanPenolakan: const [],
        clearCatatanPenolakan: true,
      );

      setState(() {
        _queue[_currentPendaftarIndex] = _currentPendaftar.copyWith(
          dokumen: updatedDocs,
        );
      });

      await _advanceOrSummarize();
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _handleTolakCurrentDoc() async {
    if (_isProcessing || _queue.isEmpty) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => _isProcessing = true);

    try {
      final currentDoc = _currentPendaftar.dokumen[_activeDocIndex];
      final result = await TolakDokumenSheet.show(
        context,
        jenisDokumen: currentDoc.kode,
        initialAlasan: currentDoc.alasanPenolakan,
        initialCatatan: currentDoc.catatanPenolakan,
      );
      if (!mounted || result == null) return;

      final updatedDocs = List<DokumenPendaftar>.from(_currentPendaftar.dokumen);
      updatedDocs[_activeDocIndex] = currentDoc.copyWith(
        status: StatusDokumen.ditolak,
        alasanPenolakan: result.alasan,
        catatanPenolakan: result.catatan,
      );

      setState(() {
        _queue[_currentPendaftarIndex] = _currentPendaftar.copyWith(
          dokumen: updatedDocs,
        );
      });

      await _advanceOrSummarize();
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  Future<void> _advanceOrSummarize() async {
    final lastDocIndex = _currentPendaftar.dokumen.length - 1;
    if (_activeDocIndex < lastDocIndex) {
      setState(() => _activeDocIndex += 1);
      return;
    }

    final confirmed =
        await RingkasanPendaftarDialog.show(context, _currentPendaftar);
    if (!mounted || !confirmed) {
      return;
    }

    final completedPendaftar = _currentPendaftar;
    final isValid = !completedPendaftar.adaDokumenDitolak;

    _history.add(
      _FastVerifyHistoryEntry(
        pendaftarIndex: _currentPendaftarIndex,
        pendaftarSnapshot: completedPendaftar,
        wasValid: isValid,
      ),
    );

    if (isValid) {
      _validCount += 1;
    } else {
      _perluRevisiCount += 1;
    }

    final isLastPendaftar = _currentPendaftarIndex >= _queue.length - 1;
    if (isLastPendaftar) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => FastVerifySelesaiScreen(
            validCount: _validCount,
            perluRevisiCount: _perluRevisiCount,
            onKembaliDashboard: widget.onKembaliDashboard,
            onLihatPendaftaran: widget.onLihatPendaftaran,
          ),
        ),
      );
      return;
    }

    setState(() {
      _currentPendaftarIndex += 1;
      _activeDocIndex = 0;
    });

    UndoSnackbar.show(
      context,
      pendaftar: completedPendaftar,
      onUndo: _handleUndo,
    );
  }

  void _handleUndo() {
    if (_history.isEmpty || !mounted) return;
    final last = _history.removeLast();

    setState(() {
      if (last.wasValid) {
        _validCount = (_validCount - 1).clamp(0, _queue.length);
      } else {
        _perluRevisiCount = (_perluRevisiCount - 1).clamp(0, _queue.length);
      }
      _queue[last.pendaftarIndex] = last.pendaftarSnapshot;
      _currentPendaftarIndex = last.pendaftarIndex;
      _activeDocIndex = last.pendaftarSnapshot.dokumen.length - 1;
    });
  }

  Future<void> _openPenampilDokumen(int docIndex) async {
    final result = await Navigator.of(context).push<PenampilBerkasResult>(
      MaterialPageRoute(
        builder: (_) => PenampilBerkasScreen(
          pendaftar: _currentPendaftar,
          initialIndex: docIndex,
          showVerificationActions: true,
        ),
      ),
    );
    if (!mounted || result == null) return;

    setState(() => _activeDocIndex = result.dokumenIndex);
    if (result.action == PenampilBerkasAction.valid) {
      await _handleValidCurrentDoc();
    } else if (result.action == PenampilBerkasAction.tolak) {
      await _handleTolakCurrentDoc();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_queue.isEmpty) {
      return FastVerifySelesaiScreen(
        validCount: _validCount,
        perluRevisiCount: _perluRevisiCount,
        onKembaliDashboard: widget.onKembaliDashboard,
        onLihatPendaftaran: widget.onLihatPendaftaran,
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Fast Verify'),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FastVerifyProgressBar(
                currentNumber: _currentPendaftarIndex + 1,
                totalCount: _queue.length,
              ),
              const SizedBox(height: AppSpacing.space16),
              PendaftarSwipeCard(
                pendaftar: _currentPendaftar,
                activeDocIndex: _activeDocIndex,
                onSwipeRight: _handleValidCurrentDoc,
                onSwipeLeft: _handleTolakCurrentDoc,
                onTapDokumen: _openPenampilDokumen,
                enabled: !_isProcessing,
              ),
              const SizedBox(height: AppSpacing.space16),
              const SwipeHintBar(),
              const SizedBox(height: AppSpacing.space12),
              FastVerifyActionBar(
                onTolak: _handleTolakCurrentDoc,
                onValid: _handleValidCurrentDoc,
                isBusy: _isProcessing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
