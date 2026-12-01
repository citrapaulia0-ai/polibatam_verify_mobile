import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/pv_app_bar.dart';
import '../../../../core/widgets/pv_badge.dart';
import '../../../../core/widgets/pv_bottom_nav.dart';
import '../../../../core/widgets/pv_card.dart';
import '../../../../core/widgets/pv_empty_state.dart';
import '../../../../core/widgets/pv_search_field.dart';
import '../../../dasbor/presentation/screens/dasbor_screen.dart';
import '../../../profil/presentation/screens/profil_screen.dart';
import '../../data/refund_dummy_data.dart';
import '../../domain/models/refund_application.dart';
import 'refund_detail_screen.dart';

enum _StatusFilter {
  semua('Semua'),
  diajukan('Diajukan'),
  diproses('Diproses'),
  danaDikembalikan('Dana Dikembalikan');

  const _StatusFilter(this.label);
  final String label;
}

enum _CategoryFilter {
  semua('Semua'),
  kuotaTidakTerpenuhi('Kuota Tidak Terpenuhi'),
  perubahanJadwal('Perubahan Jadwal'),
  alasanPribadi('Alasan Pribadi');

  const _CategoryFilter(this.label);
  final String label;

  RefundCategory? get category => switch (this) {
    semua => null,
    kuotaTidakTerpenuhi => RefundCategory.kuotaTidakTerpenuhi,
    perubahanJadwal => RefundCategory.perubahanJadwal,
    alasanPribadi => RefundCategory.alasanPribadi,
  };
}

class RefundListScreen extends StatefulWidget {
  const RefundListScreen({super.key, this.applications});

  final List<RefundApplication>? applications;

  @override
  State<RefundListScreen> createState() => _RefundListScreenState();
}

class _RefundListScreenState extends State<RefundListScreen> {
  late final List<RefundApplication> _applications;
  _StatusFilter _statusFilter = _StatusFilter.semua;
  _CategoryFilter _categoryFilter = _CategoryFilter.semua;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _applications = widget.applications ?? RefundDummyData.createList();
    for (final application in _applications) {
      application.addListener(_onApplicationChanged);
    }
  }

  @override
  void dispose() {
    for (final application in _applications) {
      application.removeListener(_onApplicationChanged);
    }
    super.dispose();
  }

  void _onApplicationChanged() {
    if (mounted) setState(() {});
  }

  List<RefundApplication> get _filteredApplications {
    final normalizedQuery = _query.trim().toLowerCase();
    return _applications.where((application) {
      final matchesQuery =
          normalizedQuery.isEmpty ||
          application.name.toLowerCase().contains(normalizedQuery) ||
          application.registrationNumber.toLowerCase().contains(
            normalizedQuery,
          );
      final matchesStatus =
          _statusFilter == _StatusFilter.semua ||
          application.status.label == _statusFilter.label;
      final selectedCategory = _categoryFilter.category;
      final matchesCategory =
          selectedCategory == null || application.category == selectedCategory;
      return matchesQuery && matchesStatus && matchesCategory;
    }).toList();
  }

  void _openDetail(RefundApplication application) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RefundDetailScreen(application: application),
      ),
    );
  }

  void _onBottomNavTap(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const DasborScreen(showBackButton: true),
          ),
        );
      case 1:
        Navigator.of(context).pushNamed('/pendaftaran');
      case 2:
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const ProfilScreen(showBackButton: true),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final applications = _filteredApplications;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const PvAppBar(title: 'Pengajuan Refund'),
      bottomNavigationBar: PvBottomNav(
        currentIndex: 1,
        items: const [
          PvBottomNavItem(label: 'Dashboard', icon: Icons.home_outlined),
          PvBottomNavItem(
            label: 'Pendaftaran',
            icon: Icons.assignment_outlined,
            activeIcon: Icons.assignment_rounded,
          ),
          PvBottomNavItem(label: 'Profil', icon: Icons.person_outline_rounded),
        ],
        onTap: _onBottomNavTap,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.space16),
        children: [
          PvSearchField(
            hintText: 'Cari nama atau pendaftaran',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: AppSpacing.space12),
          Wrap(
            spacing: AppSpacing.space8,
            runSpacing: AppSpacing.space8,
            children: [
              _RefundDropdownFilter<_StatusFilter>(
                maximumWidth: 160,
                value: _statusFilter,
                values: _StatusFilter.values,
                labelBuilder: (filter) => filter.label,
                selectedLabelBuilder: (filter) => 'Status: ${filter.label}',
                isSelected: (filter) => _statusFilter == filter,
                onChanged: (filter) {
                  if (filter != null) setState(() => _statusFilter = filter);
                },
              ),
              _RefundDropdownFilter<_CategoryFilter>(
                maximumWidth: 180,
                value: _categoryFilter,
                values: _CategoryFilter.values,
                labelBuilder: (filter) => filter.label,
                selectedLabelBuilder: (filter) => 'Kategori: ${filter.label}',
                isSelected: (filter) => _categoryFilter == filter,
                onChanged: (filter) {
                  if (filter != null) setState(() => _categoryFilter = filter);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          Text(
            '${applications.length} pengajuan refund',
            style: AppTextStyles.label.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.space8),
          if (applications.isEmpty)
            const PvCard(
              child: PvEmptyState(
                title: 'Pengajuan tidak ditemukan',
                subtitle: 'Coba ubah kata pencarian atau filter.',
                compact: true,
              ),
            )
          else
            for (final application in applications) ...[
              _RefundApplicationCard(
                application: application,
                onTap: () => _openDetail(application),
              ),
              const SizedBox(height: AppSpacing.space8),
            ],
        ],
      ),
    );
  }
}

class _FilterMenuItem extends StatelessWidget {
  const _FilterMenuItem({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
        if (selected)
          const Icon(Icons.check_rounded, size: 18, color: AppColors.primary),
      ],
    );
  }
}

class _RefundDropdownFilter<T extends Object> extends StatelessWidget {
  const _RefundDropdownFilter({
    required this.maximumWidth,
    required this.value,
    required this.values,
    required this.labelBuilder,
    required this.selectedLabelBuilder,
    required this.isSelected,
    required this.onChanged,
  });

  final double maximumWidth;
  final T value;
  final List<T> values;
  final String Function(T) labelBuilder;
  final String Function(T) selectedLabelBuilder;
  final bool Function(T) isSelected;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space8),
      constraints: BoxConstraints(maxWidth: maximumWidth),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          isDense: true,
          menuWidth: 280,
          borderRadius: BorderRadius.circular(AppSpacing.radiusControl),
          dropdownColor: AppColors.surface,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.textPrimary,
          ),
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
          selectedItemBuilder: (context) => values
              .map(
                (option) => Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    selectedLabelBuilder(option),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(),
          items: values
              .map(
                (option) => DropdownMenuItem<T>(
                  value: option,
                  child: _FilterMenuItem(
                    label: labelBuilder(option),
                    selected: isSelected(option),
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _RefundApplicationCard extends StatelessWidget {
  const _RefundApplicationCard({
    required this.application,
    required this.onTap,
  });

  final RefundApplication application;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PvCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  application.name,
                  style: AppTextStyles.subheading,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.space8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space4),
          Text(
            'No. Pendaftaran ${application.registrationNumber}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(
            application.category.label,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.space8),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatRupiah(application.refundAmount),
                  style: AppTextStyles.title.copyWith(color: AppColors.primary),
                ),
              ),
              PvBadge(
                label: application.status.label,
                variant: _statusBadgeVariant(application.status),
                compact: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

PvBadgeVariant _statusBadgeVariant(RefundStatus status) => switch (status) {
  RefundStatus.diajukan => PvBadgeVariant.pending,
  RefundStatus.diproses => PvBadgeVariant.info,
  RefundStatus.danaDikembalikan => PvBadgeVariant.approved,
};
