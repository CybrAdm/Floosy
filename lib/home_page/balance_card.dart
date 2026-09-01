import 'package:flosy/home_page/Cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/home_page/transaction_tile.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/empty_state.dart';
import 'package:flosy/budget_progress.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeContent extends StatelessWidget {
  final HomeLoaded state;
  final bool isDark;
  final Color textColor;
  final Color secondaryText;

  const HomeContent({
    super.key,
    required this.state,
    required this.isDark,
    required this.textColor,
    required this.secondaryText,
  });

  String _firstTwoNames(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return fullName;
    if (parts.length == 1) return parts.first;
    return '${parts[0]} ${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final fullName = context.select((ProfileCubit cubit) => cubit.state.name);
    final welcomeName = _firstTwoNames(fullName);
    final symbol = context.select((CurrencyCubit cubit) => cubit.state.symbol);
    final t =
        appTranslations[context.select(
          (LanguageCubit cubit) => cubit.state.code,
        )]!;

    // ألوان كرت الرصيد حسب الـ Theme
    final cardBgColor = isDark ? null : Colors.white;
    final cardTextColor = isDark ? AppColors.textPrimaryDark : Colors.black;
    final cardSubTextColor = isDark
        ? AppColors.textPrimaryDark
        : Colors.grey.shade600;
    final cardBorderColor = isDark ? AppColors.border : Colors.grey.shade300;

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Icon(
              Icons.waving_hand,
              size: 32,
              color: isDark ? Colors.white : Colors.black,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${t['welcome']}, $welcomeName',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                  fontFamily: 'Sora',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardBgColor,
            gradient: isDark ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(18),
            border: isDark ? null : Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: isDark ? 4 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t['currentbalance']!,
                style: TextStyle(fontSize: 20, color: cardSubTextColor),
              ),
              const SizedBox(height: 4),
              Text(
                '${state.balance.toStringAsFixed(0)} $symbol',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: cardTextColor,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: cardBorderColor, width: 0.5),
                  ),
                ),
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['income']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: cardSubTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '+${state.totalIncome.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.income,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          t['expense']!,
                          style: TextStyle(
                            fontSize: 10,
                            color: cardSubTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '-${state.totalExpense.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.expense,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        BlocBuilder<BudgetCubit, BudgetState>(
          builder: (context, budget) {
            return BudgetProgressCard(
              spent: budget.spent,
              limit: budget.budgetLimit,
              symbol: symbol,
              title: t['budget'] ?? 'Budget',
              usedLabel:
                  t['budgetUsed'] ?? '{spent} {symbol} of {limit} {symbol}',
              isDark: isDark,
            );
          },
        ),
        Text(
          t['lasttransactions']!,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        const SizedBox(height: 10),
        if (state.transactions.isEmpty)
          EmptyState(
            icon: Icons.receipt_long_outlined,
            title: t['emptyTitle']!,
            subtitle: t['emptySubtitle']!,
          )
        else
          ...state.transactions
              .take(5)
              .map((tx) => TransactionCard(tx: tx, symbol: symbol)),
      ],
    );
  }
}
