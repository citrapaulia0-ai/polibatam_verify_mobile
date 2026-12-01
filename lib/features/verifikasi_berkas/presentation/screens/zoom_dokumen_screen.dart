import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/models/pendaftar.dart';

/// V2 · Zoom Dokumen — menampilkan dokumen pendaftar dengan InteractiveViewer dan kontrol zoom.
class ZoomDokumenScreen extends StatefulWidget {
  const ZoomDokumenScreen({
    super.key,
    required this.pendaftar,
    this.initialIndex = 0,
  });

  final Pendaftar pendaftar;
  final int initialIndex;

  @override
  State<ZoomDokumenScreen> createState() => _ZoomDokumenScreenState();
}

class _ZoomDokumenScreenState extends State<ZoomDokumenScreen> {
  static const double _minScale = 1.0;
  static const double _maxScale = 3.0;
  static const double _defaultScale = 1.5;

  late int _currentIndex;
  late final TransformationController _transformController;
  double _currentScale = _defaultScale;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, widget.pendaftar.dokumen.length - 1);
    _transformController = TransformationController(
      Matrix4.identity()..scale(_defaultScale),
    );
    _transformController.addListener(_syncScaleFromMatrix);
  }

  @override
  void dispose() {
    _transformController.removeListener(_syncScaleFromMatrix);
    _transformController.dispose();
    super.dispose();
  }

  void _syncScaleFromMatrix() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    if ((scale - _currentScale).abs() > 0.01 && mounted) {
      setState(() => _currentScale = scale.clamp(_minScale, _maxScale));
    }
  }

  void _setScale(double newScale) {
    final clamped = newScale.clamp(_minScale, _maxScale);
    _transformController.value = Matrix4.identity()..scale(clamped);
    setState(() => _currentScale = clamped);
  }

  void _handleDoubleTap() {
    if (_currentScale > 1.2) {
      _setScale(1.0);
    } else {
      _setScale(_defaultScale);
    }
  }

  void _selectDocument(int index) {
    setState(() => _currentIndex = index);
    _setScale(_defaultScale);
  }

  @override
  Widget build(BuildContext context) {
    final dokumen = widget.pendaftar.dokumen[_currentIndex];
    final zoomPercent = '${(_currentScale * 100).round()}%';

    return Scaffold(
      backgroundColor: AppColors.primaryDark,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: AppColors.surface),
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          dokumen.kode,
          style: AppTextStyles.title.copyWith(color: AppColors.surface),
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Mengunduh ${dokumen.kode}...'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(
              Icons.download_rounded,
              size: 16,
              color: AppColors.surface,
            ),
            label: Text(
              'Unduh',
              style: AppTextStyles.label.copyWith(color: AppColors.surface),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: GestureDetector(
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transformController,
                  minScale: _minScale,
                  maxScale: _maxScale,
                  boundaryMargin: const EdgeInsets.all(AppSpacing.space32),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space24),
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(
                          maxWidth: AppSpacing.contentWidth,
                        ),
                        padding: const EdgeInsets.all(AppSpacing.space20),
                        decoration: BoxDecoration(
                          color: AppColors.interactiveCard,
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusCard),
                          border: Border.all(
                            color: AppColors.accentBorder,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              dokumen.judulHeader,
                              style: AppTextStyles.label.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              'CONTOH DOKUMEN',
                              style: AppTextStyles.micro.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space16),
                            Text(
                              widget.pendaftar.nama,
                              style: AppTextStyles.headingMedium,
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              widget.pendaftar.nik,
                              style: AppTextStyles.body,
                            ),
                            const SizedBox(height: AppSpacing.space12),
                            Text(
                              widget.pendaftar.peminatan,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.space4),
                            Text(
                              'Dokumen pendaftaran microcredential',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space20,
                vertical: AppSpacing.space12,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Cubit / ketuk dua kali untuk memperbesar',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.borderStrong,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.space8,
                      vertical: AppSpacing.space4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusControl),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove_rounded, size: 18),
                          color: AppColors.textPrimary,
                          onPressed: () => _setScale(_currentScale - 0.25),
                          tooltip: 'Perkecil',
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.space8,
                          ),
                          child: Text(
                            zoomPercent,
                            style: AppTextStyles.labelCompact,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.add_rounded, size: 18),
                          color: AppColors.textPrimary,
                          onPressed: () => _setScale(_currentScale + 0.25),
                          tooltip: 'Perbesar',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space16),
                  Row(
                    children: [
                      for (var i = 0; i < widget.pendaftar.dokumen.length; i++) ...[
                        Expanded(
                          child: _DocumentTabButton(
                            label: widget.pendaftar.dokumen[i].kode,
                            isSelected: i == _currentIndex,
                            onTap: () => _selectDocument(i),
                          ),
                        ),
                        if (i < widget.pendaftar.dokumen.length - 1)
                          const SizedBox(width: AppSpacing.space8),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentTabButton extends StatelessWidget {
  const _DocumentTabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelCompact.copyWith(
            color: isSelected ? AppColors.surface : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
