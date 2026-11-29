import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_tokens.dart';

class AppNavItem {
  const AppNavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Navigasi bawah 4 tab (Beranda, Kuota, Antrean, Profil) bergaya Figma.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  static const items = [
    AppNavItem('Beranda', Icons.home_outlined),
    AppNavItem('Kuota', Icons.grid_view_rounded),
    AppNavItem('Antrean', Icons.schedule_rounded),
    AppNavItem('Profil', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.r20),
        ),
        boxShadow: AppShadows.nav,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: items[i],
                    selected: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.r14),
        onTap: onTap,
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            color: selected ? AppColors.tealTint : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.r14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, size: 20, color: color),
              const SizedBox(height: 3),
              Text(
                item.label,
                style: (selected ? AppTextStyles.microBold : AppTextStyles.micro)
                    .copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
