import 'package:flutter/material.dart';
import 'package:manne_royale/core/utils/app_colors.dart';

class LivreurBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const LivreurBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  static const List<({IconData icon, String label})> items = [
    (icon: Icons.home_rounded, label: 'Accueil'),
    (icon: Icons.headset_mic_outlined, label: 'Support'),
    (icon: Icons.calendar_month_outlined, label: 'Activités'),
    (icon: Icons.account_balance_wallet_outlined, label: 'Portefeuille'),
    (icon: Icons.person_outline, label: 'Compte'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 65,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final selected = selectedIndex == index;

          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.tint : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      item.icon,
                      size: 19,
                      color: selected ? AppColors.olive : AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9,
                      fontWeight: selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: selected ? AppColors.olive : AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
