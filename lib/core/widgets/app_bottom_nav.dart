import 'package:flutter/material.dart';

import 'pv_bottom_nav.dart';

/// Bilah navigasi bawah utama aplikasi (3 tab: Dashboard, Pendaftaran, Profil).
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<PvBottomNavItem> mainTabs = [
    PvBottomNavItem(
      label: 'Dashboard',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    PvBottomNavItem(
      label: 'Pendaftaran',
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
    ),
    PvBottomNavItem(
      label: 'Profil',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return PvBottomNav(
      currentIndex: currentIndex,
      onTap: onTap,
      items: mainTabs,
    );
  }
}
