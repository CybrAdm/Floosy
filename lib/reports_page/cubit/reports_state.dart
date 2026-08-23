import 'package:flutter/foundation.dart';

enum ChartView { pie, bar }

enum ReportType { income, expense }

enum DateFilter { allTime, thisMonth, thisWeek }

enum SortOrder { newest, highestAmount, lowestAmount }

@immutable
class ReportCategory {
  const ReportCategory({
    required this.name,
    required this.amount,
    required this.transactionCount,
    required this.latestTransactionDate,
  });

  final String name;
  final double amount;
  final int transactionCount;
  final DateTime latestTransactionDate;
}

@immutable
class ReportSummary {
  ReportSummary({
    required Iterable<ReportCategory> categories,
    required this.totalAmount,
    required this.transactionCount,
  }) : categories = List<ReportCategory>.unmodifiable(categories);

  final List<ReportCategory> categories;
  final double totalAmount;
  final int transactionCount;

  bool get isEmpty => transactionCount == 0;
}

@immutable
class ReportsState {
  const ReportsState({
    this.activeChart = ChartView.pie,
    this.activeReport = ReportType.expense,
    this.dateFilter = DateFilter.allTime,
    this.sortOrder = SortOrder.newest,
  });

  final ChartView activeChart;
  final ReportType activeReport;
  final DateFilter dateFilter;
  final SortOrder sortOrder;

  ReportsState copyWith({
    ChartView? activeChart,
    ReportType? activeReport,
    DateFilter? dateFilter,
    SortOrder? sortOrder,
  }) {
    return ReportsState(
      activeChart: activeChart ?? this.activeChart,
      activeReport: activeReport ?? this.activeReport,
      dateFilter: dateFilter ?? this.dateFilter,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
