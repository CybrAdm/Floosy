import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/add_transctions/expense_category.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/home_page/Cubit/home_state.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'cubit/reports_cubit.dart';
import 'cubit/reports_state.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isDark = context.watch<ThemeCubit>().state;
        final symbol = context.watch<CurrencyCubit>().state.symbol;

        final backgroundColor = isDark
            ? const Color(0xFF121212)
            : AppColors.background;
        final textColor = isDark ? Colors.white : Colors.black;
        final cardBackgroundColor = isDark
            ? const Color(0xFF2C2C2C)
            : Colors.white;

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
                      style: const TextStyle(color: Colors.grey),
                    ),
                  );
                }
                if (homeState is! HomeLoaded) {
                  return const SizedBox();
                }

                return BlocBuilder<ReportsCubit, ReportsState>(
                  builder: (context, state) {
                    final summary = ReportsCubit.summaryFor(
                      state,
                      homeState.transactions,
                    );
                    final chartCategories = _chartCategories(
                      summary.categories,
                      t['other']!,
                    );

                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t['reports']!,
                                style: TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: textColor,
                                  fontFamily: 'Sora',
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: state.activeChart == ChartView.pie
                                  ? t['showBarChart']
                                  : t['showPieChart'],
                              onPressed: () {
                                context.read<ReportsCubit>().toggleChartType();
                              },
                              icon: Icon(
                                state.activeChart == ChartView.pie
                                    ? Icons.bar_chart_rounded
                                    : Icons.pie_chart_rounded,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        _ReportControls(
                          state: state,
                          t: t,
                          cardBackgroundColor: cardBackgroundColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 20),
                        _OverviewCard(
                          state: state,
                          summary: summary,
                          chartCategories: chartCategories,
                          symbol: symbol,
                          t: t,
                          cardBackgroundColor: cardBackgroundColor,
                          textColor: textColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 24),
                        _DetailsHeader(
                          state: state,
                          t: t,
                          textColor: textColor,
                          cardBackgroundColor: cardBackgroundColor,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 12),
                        if (summary.isEmpty)
                          _EmptyDetails(
                            t: t,
                            cardBackgroundColor: cardBackgroundColor,
                            isDark: isDark,
                          )
                        else
                          ...summary.categories.map(
                            (category) => _CategoryTile(
                              category: category,
                              totalAmount: summary.totalAmount,
                              symbol: symbol,
                              t: t,
                              cardBackgroundColor: cardBackgroundColor,
                              isDark: isDark,
                            ),
                          ),
                      ],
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
}

class _ReportControls extends StatelessWidget {
  const _ReportControls({
    required this.state,
    required this.t,
    required this.cardBackgroundColor,
    required this.isDark,
  });

  final ReportsState state;
  final Map<String, String> t;
  final Color cardBackgroundColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : Colors.black;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: isDark ? 4 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          SegmentedButton<ReportType>(
            segments: [
              ButtonSegment<ReportType>(
                value: ReportType.expense,
                label: Text(t['expenses']!),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              ButtonSegment<ReportType>(
                value: ReportType.income,
                label: Text(t['income']!),
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
            ],
            selected: {state.activeReport},
            showSelectedIcon: false,
            style: ButtonStyle(
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return isDark ? Colors.black : Colors.white;
                }
                return textColor;
              }),
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return isDark ? Colors.white : AppColors.primary;
                }
                return isDark ? const Color(0xFF1E1E1E) : Colors.grey.shade100;
              }),
            ),
            onSelectionChanged: (selection) {
              context.read<ReportsCubit>().setReportType(selection.first);
            },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<DateFilter>(
            key: ValueKey(state.dateFilter),
            initialValue: state.dateFilter,
            isExpanded: true,
            dropdownColor: cardBackgroundColor,
            style: TextStyle(color: textColor, fontFamily: 'Sora'),
            decoration: InputDecoration(
              labelText: t['period'],
              labelStyle: TextStyle(
                color: isDark ? Colors.grey : Colors.grey.shade700,
              ),
              prefixIcon: Icon(Icons.calendar_month_outlined, color: textColor),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? Colors.grey : Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? Colors.white : AppColors.primary,
                ),
              ),
            ),
            items: [
              DropdownMenuItem(
                value: DateFilter.allTime,
                child: Text(t['allTime']!),
              ),
              DropdownMenuItem(
                value: DateFilter.thisMonth,
                child: Text(t['thisMonth']!),
              ),
              DropdownMenuItem(
                value: DateFilter.thisWeek,
                child: Text(t['thisWeek']!),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                context.read<ReportsCubit>().setDateFilter(value);
              }
            },
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.state,
    required this.summary,
    required this.chartCategories,
    required this.symbol,
    required this.t,
    required this.cardBackgroundColor,
    required this.textColor,
    required this.isDark,
  });

  final ReportsState state;
  final ReportSummary summary;
  final List<ReportCategory> chartCategories;
  final String symbol;
  final Map<String, String> t;
  final Color cardBackgroundColor;
  final Color textColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final isExpense = state.activeReport == ReportType.expense;
    final accentColor = isExpense ? AppColors.expense : AppColors.income;
    final countLabel = summary.transactionCount == 1
        ? t['transactionOne']!
        : t['transactions']!;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: isDark ? 4 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: accentColor.withValues(alpha: 0.14),
                foregroundColor: accentColor,
                child: Icon(
                  isExpense
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isExpense ? t['totalExpenses']! : t['totalIncome']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        fontSize: 16,
                        fontFamily: 'Sora',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_dateFilterLabel(state.dateFilter, t)} • ${summary.transactionCount} $countLabel',
                      style: TextStyle(
                        color: isDark ? Colors.grey : Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _formatAmount(summary.totalAmount, symbol),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 28,
              color: textColor,
              fontFamily: 'Sora',
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 240,
            child: summary.isEmpty
                ? _EmptyChart(t: t, isDark: isDark)
                : state.activeChart == ChartView.pie
                ? _PieChart(
                    categories: chartCategories,
                    totalAmount: summary.totalAmount,
                    symbol: symbol,
                    t: t,
                    isDark: isDark,
                  )
                : _BarChart(
                    categories: chartCategories,
                    symbol: symbol,
                    isDark: isDark,
                  ),
          ),
          if (summary.categories.length > chartCategories.length) ...[
            const SizedBox(height: 8),
            Text(
              t['chartGroupsOther']!,
              style: TextStyle(
                color: isDark ? Colors.grey : Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailsHeader extends StatelessWidget {
  const _DetailsHeader({
    required this.state,
    required this.t,
    required this.textColor,
    required this.cardBackgroundColor,
    required this.isDark,
  });

  final ReportsState state;
  final Map<String, String> t;
  final Color textColor;
  final Color cardBackgroundColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            t['categoryDetails']!,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: textColor,
              fontFamily: 'Sora',
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: cardBackgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: isDark ? null : Border.all(color: Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<SortOrder>(
              value: state.sortOrder,
              isDense: true,
              dropdownColor: cardBackgroundColor,
              style: TextStyle(color: textColor, fontFamily: 'Sora'),
              items: [
                DropdownMenuItem(
                  value: SortOrder.newest,
                  child: Text(t['newestActivity']!),
                ),
                DropdownMenuItem(
                  value: SortOrder.highestAmount,
                  child: Text(t['highestAmount']!),
                ),
                DropdownMenuItem(
                  value: SortOrder.lowestAmount,
                  child: Text(t['lowestAmount']!),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<ReportsCubit>().setSortOrder(value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.t, required this.isDark});

  final Map<String, String> t;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.receipt_long_outlined, size: 52, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            t['noMatchPeriod']!,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black,
              fontFamily: 'Sora',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t['tryAnotherPeriod']!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _EmptyDetails extends StatelessWidget {
  const _EmptyDetails({
    required this.t,
    required this.cardBackgroundColor,
    required this.isDark,
  });

  final Map<String, String> t;
  final Color cardBackgroundColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.pie_chart_outline_rounded,
            size: 42,
            color: Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            t['noCategoryDetails']!,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : Colors.black,
              fontFamily: 'Sora',
            ),
          ),
        ],
      ),
    );
  }
}

class _PieChart extends StatelessWidget {
  const _PieChart({
    required this.categories,
    required this.totalAmount,
    required this.symbol,
    required this.t,
    required this.isDark,
  });

  final List<ReportCategory> categories;
  final double totalAmount;
  final String symbol;
  final Map<String, String> t;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sectionsSpace: 3,
            centerSpaceRadius: 54,
            sections: categories.map((category) {
              final percentage = category.amount / totalAmount * 100;
              final showLabel = percentage >= 8;
              return PieChartSectionData(
                color: _categoryColor(category.name),
                value: category.amount,
                radius: 54,
                title: showLabel ? '${percentage.toStringAsFixed(0)}%' : '',
                titleStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              );
            }).toList(),
          ),
        ),
        IgnorePointer(
          child: SizedBox(
            width: 112,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  t['total']!,
                  style: TextStyle(
                    color: isDark ? Colors.grey : Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatAmount(totalAmount, symbol),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isDark ? Colors.white : Colors.black,
                      fontFamily: 'Sora',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.categories,
    required this.symbol,
    required this.isDark,
  });

  final List<ReportCategory> categories;
  final String symbol;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    var highestAmount = 0.0;
    for (final category in categories) {
      if (category.amount > highestAmount) {
        highestAmount = category.amount;
      }
    }
    final maxY = highestAmount == 0 ? 1.0 : highestAmount * 1.2;
    final barWidth = (160 / categories.length).clamp(12.0, 30.0).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            tooltipBorderRadius: BorderRadius.circular(12),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipColor: (_) =>
                isDark ? const Color(0xFF1E1E1E) : Colors.black,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final categoryIndex = group.x.toInt();
              if (categoryIndex < 0 || categoryIndex >= categories.length) {
                return null;
              }
              final category = categories[categoryIndex];
              return BarTooltipItem(
                '${category.name}\n${_formatAmount(category.amount, symbol)}',
                const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Sora',
                ),
              );
            },
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (_) {
            return FlLine(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.08),
              strokeWidth: 1,
            );
          },
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              interval: 1,
              getTitlesWidget: (value, _) {
                final index = value.toInt();
                if (index < 0 || index >= categories.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SizedBox(
                    width: 52,
                    child: Text(
                      categories[index].name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isDark ? Colors.grey : Colors.grey.shade700,
                        fontSize: 10,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
        ),
        barGroups: List<BarChartGroupData>.generate(categories.length, (index) {
          final category = categories[index];
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: category.amount,
                width: barWidth,
                color: _categoryColor(category.name),
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.totalAmount,
    required this.symbol,
    required this.t,
    required this.cardBackgroundColor,
    required this.isDark,
  });

  final ReportCategory category;
  final double totalAmount;
  final String symbol;
  final Map<String, String> t;
  final Color cardBackgroundColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final color = _categoryColor(category.name);
    final percentage = category.amount / totalAmount;
    final percentageLabel = (percentage * 100).toStringAsFixed(1);
    final countLabel = category.transactionCount == 1
        ? t['transactionOne']!
        : t['transactions']!;
    final name = category.name == 'Uncategorized'
        ? t['uncategorized']!
        : (t[translationKeyForCategory(
                category.name,
                TransactionType.expense,
              )] ??
              t[translationKeyForCategory(
                category.name,
                TransactionType.income,
              )] ??
              category.name);
    final textColor = isDark ? Colors.white : Colors.black;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.3)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: isDark ? 4 : 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: textColor,
                          fontFamily: 'Sora',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$percentageLabel%',
                      style: TextStyle(
                        color: isDark ? Colors.grey : Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: percentage.clamp(0.0, 1.0),
                  color: color,
                  backgroundColor: color.withValues(alpha: 0.14),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(99),
                ),
                const SizedBox(height: 7),
                Text(
                  '${category.transactionCount} $countLabel',
                  style: TextStyle(
                    color: isDark ? Colors.grey : Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            _formatAmount(category.amount, symbol),
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: textColor,
              fontFamily: 'Sora',
            ),
          ),
        ],
      ),
    );
  }
}

const List<Color> _categoryPalette = [
  Color(0xFF4F46E5),
  Color(0xFFDC2626),
  Color(0xFF059669),
  Color(0xFFD97706),
  Color(0xFF7C3AED),
  Color(0xFF0891B2),
  Color(0xFFDB2777),
  Color(0xFF65A30D),
];

Color _categoryColor(String category) {
  var hash = 0;
  for (final codeUnit in category.toLowerCase().codeUnits) {
    hash = (hash * 31 + codeUnit) & 0x7fffffff;
  }
  return _categoryPalette[hash % _categoryPalette.length];
}

List<ReportCategory> _chartCategories(
  List<ReportCategory> categories,
  String otherLabel,
) {
  const maximumCategories = 6;
  final ranked = List<ReportCategory>.from(categories)
    ..sort((first, second) {
      final result = second.amount.compareTo(first.amount);
      if (result != 0) return result;
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });

  if (ranked.length <= maximumCategories) return ranked;

  final visible = ranked.take(maximumCategories - 1).toList();
  final remaining = ranked.skip(maximumCategories - 1).toList();
  var amount = 0.0;
  var transactionCount = 0;
  var latestDate = remaining.first.latestTransactionDate;
  for (final category in remaining) {
    amount += category.amount;
    transactionCount += category.transactionCount;
    if (category.latestTransactionDate.isAfter(latestDate)) {
      latestDate = category.latestTransactionDate;
    }
  }
  visible.add(
    ReportCategory(
      name: otherLabel,
      amount: amount,
      transactionCount: transactionCount,
      latestTransactionDate: latestDate,
    ),
  );
  return visible;
}

String _formatAmount(double amount, String symbol) {
  return '${amount.toStringAsFixed(0)} $symbol';
}

String _dateFilterLabel(DateFilter filter, Map<String, String> t) {
  switch (filter) {
    case DateFilter.allTime:
      return t['allTime']!;
    case DateFilter.thisMonth:
      return t['thisMonth']!;
    case DateFilter.thisWeek:
      return t['thisWeek']!;
  }
}
