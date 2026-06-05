import 'package:flutter/material.dart';

import '../../features/collection/presentation/pages/collection_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/scanner/presentation/pages/scanner_page.dart';
import '../../features/search/presentation/pages/search_page.dart';
import '../../features/statistics/presentation/pages/statistics_page.dart';
import '../theme/app_colors.dart';

/// Coquille principale de l'application : héberge les onglets et la barre de
/// navigation inférieure.
///
/// - Le corps utilise un [IndexedStack] afin de **préserver l'état** de chaque
///   onglet (scroll, recherche en cours…) lors des changements.
/// - L'onglet central « Scanner » n'est pas un onglet persistant : il **pousse**
///   l'écran plein écran du scanner (caméra) puis revient.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  /// Index dans l'[IndexedStack] (4 pages persistantes).
  int _stackIndex = 0;

  /// Index sélectionné dans la barre (0,1,3,4 ; le 2 = Scanner est transitoire).
  int _navIndex = 0;

  /// Les 4 pages persistantes (l'ordre suit la barre, scanner exclu).
  static const List<Widget> _pages = [
    DashboardPage(), // nav 0
    SearchPage(), // nav 1
    CollectionPage(), // nav 3
    StatisticsPage(), // nav 4
  ];

  /// Conversion index de barre → index de pile (saute le slot Scanner).
  int _navToStack(int nav) => nav < 2 ? nav : nav - 1;

  void _onSelect(int nav) {
    if (nav == 2) {
      // Scanner : on ouvre l'écran caméra par-dessus.
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ScannerPage()),
      );
      return;
    }
    setState(() {
      _navIndex = nav;
      _stackIndex = _navToStack(nav);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _stackIndex, children: _pages),
      bottomNavigationBar: _PopoNavBar(
        currentIndex: _navIndex,
        onSelect: _onSelect,
      ),
    );
  }
}

/// Barre de navigation custom Neo-Dark avec un bouton Scanner central mis en
/// avant (accent néon).
class _PopoNavBar extends StatelessWidget {
  const _PopoNavBar({required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const _items = <({IconData icon, String label})>[
    (icon: Icons.home_rounded, label: 'Accueil'),
    (icon: Icons.search_rounded, label: 'Recherche'),
    (icon: Icons.qr_code_scanner_rounded, label: 'Scan'),
    (icon: Icons.style_rounded, label: 'Collection'),
    (icon: Icons.bar_chart_rounded, label: 'Stats'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.96),
        border: const Border(
          top: BorderSide(color: AppColors.surfaceOverlay),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _items.length; i++)
                _NavItem(
                  icon: _items[i].icon,
                  label: _items[i].label,
                  isCenter: i == 2,
                  selected: i == currentIndex,
                  onTap: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isCenter,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool isCenter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Bouton Scanner central : pastille accentuée et surélevée.
    if (isCenter) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.accent, AppColors.accentSecondary],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.accent.withValues(alpha: 0.5),
                blurRadius: 14,
                spreadRadius: 1,
              ),
            ],
          ),
          child: const Icon(Icons.qr_code_scanner_rounded,
              color: Colors.white, size: 26),
        ),
      );
    }

    final color = selected ? AppColors.accent : AppColors.textTertiary;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
