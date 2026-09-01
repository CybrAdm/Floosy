import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/home_page/home_page.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/settings_page/main.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/transactions_page/transaction_page.dart';
import 'package:flosy/reports_page/reports_screen.dart';
import 'package:flosy/transaction_actions.dart';

class NavBar extends StatefulWidget {
  const NavBar({super.key});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const TransactionsPage(),
    const ReportsScreen(),
    const SettingsScreen(),
  ];

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required bool isDark,
  }) {
    final selected = _selectedIndex == index;
    final color = selected
        ? (isDark ? Colors.white : AppColors.primary)
        : AppColors.textSecondary;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        child: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? activeIcon : icon, color: color, size: 22),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  color: color,
                  height: 1.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isDark = context.watch<ThemeCubit>().state;
        final backgroundColor = isDark
            ? AppColors.backgroundDark
            : AppColors.background;
        final navColor = isDark ? AppColors.cardDark : AppColors.card;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: IndexedStack(index: _selectedIndex, children: _screens),
          floatingActionButton: SizedBox(
            width: 72,
            height: 72,
            child: FloatingActionButton(
              onPressed: () => openTransactionEditor(context),
              backgroundColor: isDark ? Colors.white : AppColors.primary,
              shape: const CircleBorder(),
              child: Icon(
                Icons.add,
                color: isDark ? Colors.black : Colors.white,
                size: 36,
              ),
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomAppBar(
            color: navColor,
            shape: const CircularNotchedRectangle(),
            notchMargin: 6,
            height: 64,
            padding: EdgeInsets.zero,
            elevation: isDark ? 0 : 8,
            child: Row(
              children: [
                _navItem(
                  index: 0,
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home,
                  label: t['home']!,
                  isDark: isDark,
                ),
                _navItem(
                  index: 1,
                  icon: Icons.list_alt_outlined,
                  activeIcon: Icons.list_alt,
                  label: t['transactions']!,
                  isDark: isDark,
                ),
                const SizedBox(width: 64),
                _navItem(
                  index: 2,
                  icon: Icons.bar_chart_outlined,
                  activeIcon: Icons.bar_chart,
                  label: t['reports']!,
                  isDark: isDark,
                ),
                _navItem(
                  index: 3,
                  icon: Icons.settings_outlined,
                  activeIcon: Icons.settings,
                  label: t['settings']!,
                  isDark: isDark,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
