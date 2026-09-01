import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'Cubit/home_cubit.dart';
import 'Cubit/home_state.dart';
import 'package:flosy/home_page/balance_card.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;
    final backgroundColor = isDark
        ? AppColors.backgroundDark
        : AppColors.background;
    final textColor = isDark
        ? AppColors.textPrimaryDark
        : AppColors.textPrimary;
    final secondaryText = isDark
        ? AppColors.textSecondaryDark
        : AppColors.textSecondary;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: BlocBuilder<LanguageCubit, LanguageState>(
          builder: (context, langState) {
            final t = appTranslations[langState.code]!;
            return BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                if (state is HomeInitial || state is HomeLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  );
                }
                if (state is HomeError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 48,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            t['loadError']!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: secondaryText),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () =>
                                context.read<HomeCubit>().getTransactions(),
                            child: Text(t['tryAgain']!),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                if (state is HomeLoaded) {
                  return HomeContent(
                    state: state,
                    isDark: isDark,
                    textColor: textColor,
                    secondaryText: secondaryText,
                  );
                }
                return const SizedBox();
              },
            );
          },
        ),
      ),
    );
  }
}
