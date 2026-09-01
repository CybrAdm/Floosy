import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/home_page/Cubit/home_state.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/home_page/transaction_tile.dart';
import 'package:flosy/empty_state.dart';
import 'package:flosy/add_transctions/expense_category.dart';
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

        // الألوان الخاصة بالـ Light Mode و Dark Mode
        final backgroundColor = isDark ? const Color(0xFF121212) : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black;
        final cardBackgroundColor = isDark
            ? const Color(0xFF2C2C2C)
            : Colors.white;
        final cardTitleColor = isDark ? Colors.white : Colors.black;
        final balanceValueColor = isDark ? Colors.white : Colors.black;
        final secondaryText = isDark ? Colors.grey : Colors.grey.shade600;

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
                    final query = filterState.query.trim().toLowerCase();
                    if (query.isNotEmpty) {
                      list = list.where((item) {
                        final title = item.title.toLowerCase();
                        final category = item.category.toLowerCase();
                        final label =
                            (t[translationKeyForCategory(
                                      item.category,
                                      item.type,
                                    )] ??
                                    item.category)
                                .toLowerCase();
                        return title.contains(query) ||
                            category.contains(query) ||
                            label.contains(query);
                      }).toList();
                    }
                    if (filterState.category != null) {
                      list = list
                          .where(
                            (item) => item.category == filterState.category,
                          )
                          .toList();
                    }
                    if (filterState.date != null) {
                      final selected = filterState.date!;
                      list = list.where((item) {
                        return item.date.year == selected.year &&
                            item.date.month == selected.month &&
                            item.date.day == selected.day;
                      }).toList();
                    }

                    final categories = homeState.transactions
                        .map((item) => item.category)
                        .toSet()
                        .toList();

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
                              border: isDark
                                  ? null
                                  : Border.all(color: Colors.grey.shade300),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t['filterByType']!,
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: cardTitleColor,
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
                                const SizedBox(height: 12),
                                TextField(
                                  onChanged: (value) => context
                                      .read<TransactionCubit>()
                                      .setQuery(value),
                                  style: TextStyle(color: cardTitleColor),
                                  decoration: InputDecoration(
                                    hintText:
                                        t['searchTransactions'] ??
                                        'Search by name',
                                    hintStyle: TextStyle(color: secondaryText),
                                    prefixIcon: Icon(
                                      Icons.search,
                                      color: secondaryText,
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? const Color(0xFF1E1E1E)
                                        : Colors.grey.shade100,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    isDense: true,
                                  ),
                                ),
                                if (categories.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      FilterChip(
                                        label: Text(
                                          t['allCategories'] ?? 'All',
                                        ),
                                        selected: filterState.category == null,
                                        onSelected: (_) => context
                                            .read<TransactionCubit>()
                                            .setCategory(null),
                                      ),
                                      ...categories.map(
                                        (name) => FilterChip(
                                          label: Text(name),
                                          selected:
                                              filterState.category == name,
                                          onSelected: (_) => context
                                              .read<TransactionCubit>()
                                              .setCategory(
                                                filterState.category == name
                                                    ? null
                                                    : name,
                                              ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                const SizedBox(height: 4),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: TextButton.icon(
                                    onPressed: () async {
                                      if (filterState.date != null) {
                                        context
                                            .read<TransactionCubit>()
                                            .setDate(null);
                                        return;
                                      }
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: DateTime.now(),
                                        firstDate: DateTime(2000),
                                        lastDate: DateTime(2100),
                                      );
                                      if (picked != null && context.mounted) {
                                        context
                                            .read<TransactionCubit>()
                                            .setDate(picked);
                                      }
                                    },
                                    icon: Icon(
                                      filterState.date == null
                                          ? Icons.calendar_today
                                          : Icons.close,
                                      size: 18,
                                    ),
                                    label: Text(
                                      filterState.date == null
                                          ? (t['filterByDate'] ?? 'Date')
                                          : '${filterState.date!.day}/${filterState.date!.month}/${filterState.date!.year}',
                                    ),
                                  ),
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
                              border: isDark
                                  ? null
                                  : Border.all(color: Colors.grey.shade300),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.05,
                                        ),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _summaryColumn(
                                  t['income']!,
                                  '+${homeState.totalIncome.toStringAsFixed(0)} $symbol',
                                  AppColors.income,
                                  secondaryText,
                                ),
                                _summaryColumn(
                                  t['expense']!,
                                  '-${homeState.totalExpense.toStringAsFixed(0)} $symbol',
                                  AppColors.expense,
                                  secondaryText,
                                ),
                                _summaryColumn(
                                  t['balance']!,
                                  '${homeState.balance.toStringAsFixed(0)} $symbol',
                                  balanceValueColor,
                                  secondaryText,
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
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (list.isEmpty)
                            EmptyState(
                              icon: homeState.transactions.isEmpty
                                  ? Icons.receipt_long_outlined
                                  : Icons.search_off,
                              title: homeState.transactions.isEmpty
                                  ? t['emptyTitle']!
                                  : t['noMatchSearch']!,
                              subtitle: homeState.transactions.isEmpty
                                  ? t['emptySubtitle']!
                                  : t['noMatchSearchHint']!,
                            )
                          else
                            ...list.map(
                              (tx) => TransactionCard(tx: tx, symbol: symbol),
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
        Text(label, style: TextStyle(color: labelColor, fontSize: 12)),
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

    // ألوان الزر بناءً على الـ Theme والـ State
    final Color buttonBgColor;
    final Color buttonTextColor;

    if (isDark) {
      buttonBgColor = selected ? Colors.white : const Color(0xFF1E1E1E);
      buttonTextColor = selected ? Colors.black : Colors.white;
    } else {
      buttonBgColor = selected ? Colors.black : Colors.grey.shade200;
      buttonTextColor = selected ? Colors.white : Colors.black;
    }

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
            color: buttonBgColor,
            borderRadius: BorderRadius.circular(10),
            border: selected && isDark
                ? Border.all(color: const Color(0xffdddddd))
                : null,
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: buttonTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
