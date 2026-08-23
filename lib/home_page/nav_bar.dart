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
import 'package:flosy/add_transctions/add_expense_screen.dart';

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
    const SettingsScreen()
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isDark = context.watch<ThemeCubit>().state;
        final backgroundColor =
            isDark ? AppColors.backgroundDark : AppColors.background;
        final navColor = isDark ? AppColors.cardDark : AppColors.card;
        final selectedColor = isDark ? Colors.white : AppColors.primary;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: IndexedStack(
            index: _selectedIndex,
            children: _screens,
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AddExpenseScreen(),
                ),
              );
            },
            backgroundColor: isDark ? Colors.white : AppColors.primary,
            shape: const CircleBorder(),
            child: Icon(Icons.add,
                color: isDark ? Colors.black : Colors.white, size: 30),
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: (index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: navColor,
            selectedItemColor: selectedColor,
            unselectedItemColor: AppColors.textSecondary,
            showUnselectedLabels: true,
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.home_outlined),
                activeIcon: const Icon(Icons.home),
                label: t['home'],
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.list_alt_outlined),
                activeIcon: const Icon(Icons.list_alt),
                label: t['transactions'],
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.bar_chart_outlined),
                activeIcon: const Icon(Icons.bar_chart),
                label: t['reports'],
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.settings_outlined),
                activeIcon: const Icon(Icons.settings),
                label: t['settings'],
              ),
            ],
          ),
        );
      },
    );
  }
}

