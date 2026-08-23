import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/cubit/home_cubit.dart';
import 'package:flosy/home_page/cubit/home_state.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/home_page/transaction_tile.dart';
import 'cubit/transaction_cubit.dart';
import 'cubit/transaction_state.dart';

class TransactionsPage extends StatelessWidget {
  const TransactionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => TransactionCubit(),
      child: const TransactionsView(),
    );
  }
}

class TransactionsView extends StatelessWidget {
  const TransactionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isDark = context.watch<ThemeCubit>().state;
        final currency = context.watch<CurrencyCubit>().state;
        final symbol = currency.symbol;
        final backgroundColor =
            isDark ? const Color(0xFF121212) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black;
        final cardBackgroundColor = isDark
            ? const Color(0xFF2C2C2C)
            : const Color(0xFF1E1E1E);
        const secondaryText = Colors.grey;

        return Scaffold(
          backgroundColor: backgroundColor,
          body: SafeArea(
            child: BlocBuilder<HomeCubit, HomeState>(
              builder: (context, homeState) {
                if (homeState is HomeInitial || homeState is HomeLoading) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  );
                }
                if (homeState is HomeError) {
                  return Center(
                    child: Text(
                      t['loadError']!,
                      style: TextStyle(color: secondaryText),
                    ),
                  );
                }
                if (homeState is! HomeLoaded) {
                  return const SizedBox();
                }

                return BlocBuilder<TransactionCubit, TransactionState>(
                  builder: (context, filterState) {
                    var list = homeState.transactions;
                    if (filterState.filter == TransactionFilter.income) {
                      list = list
                          .where((e) => e.type == TransactionType.income)
                          .toList();
                    } else if (filterState.filter ==
                        TransactionFilter.expense) {
                      list = list
                          .where((e) => e.type == TransactionType.expense)
                          .toList();
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t['transactionsbar']!,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                              fontFamily: 'Sora',
                            ),
                          ),
                          const SizedBox(height: 25),
                          Container(
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: cardBackgroundColor,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t['filterByType']!,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    filterButton(
                                      context,
                                      t['all']!,
                                      TransactionFilter.all,
                                      filterState.filter,
                                      isDark,
                                    ),
                                    filterButton(
                                      context,
                                      t['income']!,
                                      TransactionFilter.income,
                                      filterState.filter,
                                      isDark,
                                    ),
                                    filterButton(
                                      context,
                                      t['expense']!,
                                      TransactionFilter.expense,
                                      filterState.filter,
                                      isDark,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: cardBackgroundColor,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _summaryColumn(
                                  t['income']!,
                                  '+${homeState.totalIncome.toStringAsFixed(0)} $symbol',
                                  AppColors.income,
                                  Colors.grey,
                                ),
                                _summaryColumn(
                                  t['expense']!,
                                  '-${homeState.totalExpense.toStringAsFixed(0)} $symbol',
                                  AppColors.expense,
                                  Colors.grey,
                                ),
                                _summaryColumn(
                                  t['balance']!,
                                  '${homeState.balance.toStringAsFixed(0)} $symbol',
                                  Colors.white,
                                  Colors.grey,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            '${list.length} ${t['transactions']}',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (list.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Center(
                                child: Text(
                                  t['noTransactions']!,
                                  style: TextStyle(color: secondaryText),
                                ),
                              ),
                            )
                          else
                            ...list.map(
                              (tx) => TransactionCard(
                                tx: tx,
                                symbol: symbol,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _summaryColumn(
    String label,
    String value,
    Color valueColor,
    Color labelColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: labelColor, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget filterButton(
    BuildContext context,
    String text,
    TransactionFilter buttonFilter,
    TransactionFilter currentFilter,
    bool isDark,
  ) {
    final selected = buttonFilter == currentFilter;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (buttonFilter == TransactionFilter.all) {
            context.read<TransactionCubit>().showAll();
          } else if (buttonFilter == TransactionFilter.income) {
            context.read<TransactionCubit>().showIncome();
          } else {
            context.read<TransactionCubit>().showExpense();
          }
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : (isDark
                    ? const Color(0xFF1E1E1E)
                    : const Color(0xFF2C2C2C)),
            borderRadius: BorderRadius.circular(10),
            border: selected
                ? Border.all(color: const Color(0xffdddddd))
                : null,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? Colors.black : Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

