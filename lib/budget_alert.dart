import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';

Future<void> showBudgetAlert(BuildContext context, BudgetState state) async {
  if (state is! BudgetWarning && state is! BudgetExceeded) return;
  if (!context.mounted) return;

  final t = appTranslations[context.read<LanguageCubit>().state.code]!;
  final symbol = context.read<CurrencyCubit>().state.symbol;
  final isDark = context.read<ThemeCubit>().state;
  final overLimit = state is BudgetExceeded && state.spent > state.budgetLimit;
  final reached = state is BudgetExceeded && !overLimit;
  final percent = state.budgetLimit <= 0
      ? 0
      : ((state.spent / state.budgetLimit) * 100).round();
  final left = (state.budgetLimit - state.spent).clamp(0, state.budgetLimit);

  final title = overLimit
      ? t['budgetOverTitle']!
      : reached
      ? t['budgetReachedTitle']!
      : t['budgetNearTitle']!;
  final body = overLimit
      ? t['budgetOverBody']!
      : reached
      ? t['budgetReachedBody']!
      : t['budgetNearBody']!
            .replaceAll('{percent}', '$percent')
            .replaceAll('{left}', '${left.toStringAsFixed(0)} $symbol');

  await showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        content: Text(
          body,
          style: TextStyle(
            color: isDark ? Colors.white70 : Colors.black87,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              t['gotIt']!,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
        ],
      );
    },
  );
}
