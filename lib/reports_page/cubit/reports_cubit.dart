import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/data/transaction_model.dart';
import 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit() : super(const ReportsState());

  void toggleChartType() {
    emit(state.copyWith(
      activeChart:
          state.activeChart == ChartView.pie ? ChartView.bar : ChartView.pie,
    ));
  }

  void setReportType(ReportType type) {
    if (state.activeReport == type) return;
    emit(state.copyWith(activeReport: type));
  }

  void setDateFilter(DateFilter filter) {
    if (state.dateFilter == filter) return;
    emit(state.copyWith(dateFilter: filter));
  }

  void setSortOrder(SortOrder order) {
    if (state.sortOrder == order) return;
    emit(state.copyWith(sortOrder: order));
  }

  static ReportSummary summaryFor(
    ReportsState state,
    List<TransactionModel> transactions, {
    DateTime? now,
  }) {
    final referenceTime = (now ?? DateTime.now()).toLocal();
    final selectedType = state.activeReport == ReportType.expense
        ? TransactionType.expense
        : TransactionType.income;

    final visible = <TransactionModel>[];
    for (final transaction in transactions) {
      if (transaction.type != selectedType || transaction.amount <= 0) {
        continue;
      }
      if (!_matchesDateFilter(transaction.date, state.dateFilter, referenceTime)) {
        continue;
      }
      visible.add(transaction);
    }

    final grouped = <String, _CategoryAccumulator>{};
    var totalAmount = 0.0;

    for (final transaction in visible) {
      totalAmount += transaction.amount;
      final category = transaction.category.trim().isEmpty
          ? 'Uncategorized'
          : transaction.category.trim();
      final existing = grouped[category];
      if (existing == null) {
        grouped[category] = _CategoryAccumulator(
          amount: transaction.amount,
          transactionCount: 1,
          latestTransactionDate: transaction.date,
        );
      } else {
        existing.add(transaction);
      }
    }

    final categories = grouped.entries
        .map(
          (entry) => ReportCategory(
            name: entry.key,
            amount: entry.value.amount,
            transactionCount: entry.value.transactionCount,
            latestTransactionDate: entry.value.latestTransactionDate,
          ),
        )
        .toList();

    categories.sort((first, second) {
      int result;
      if (state.sortOrder == SortOrder.newest) {
        result = second.latestTransactionDate
            .compareTo(first.latestTransactionDate);
      } else if (state.sortOrder == SortOrder.highestAmount) {
        result = second.amount.compareTo(first.amount);
      } else {
        result = first.amount.compareTo(second.amount);
      }
      if (result != 0) return result;
      return first.name.toLowerCase().compareTo(second.name.toLowerCase());
    });

    return ReportSummary(
      categories: categories,
      totalAmount: totalAmount,
      transactionCount: visible.length,
    );
  }

  static bool _matchesDateFilter(
    DateTime transactionDate,
    DateFilter filter,
    DateTime now,
  ) {
    final localDate = transactionDate.toLocal();
    if (localDate.isAfter(now)) return false;

    switch (filter) {
      case DateFilter.allTime:
        return true;
      case DateFilter.thisMonth:
        return localDate.year == now.year && localDate.month == now.month;
      case DateFilter.thisWeek:
        final today = DateTime(now.year, now.month, now.day);
        final startOfWeek = today.subtract(
          Duration(days: today.weekday - DateTime.monday),
        );
        return !localDate.isBefore(startOfWeek);
    }
  }
}

class _CategoryAccumulator {
  _CategoryAccumulator({
    required this.amount,
    required this.transactionCount,
    required this.latestTransactionDate,
  });

  double amount;
  int transactionCount;
  DateTime latestTransactionDate;

  void add(TransactionModel transaction) {
    amount += transaction.amount;
    transactionCount += 1;
    if (transaction.date.isAfter(latestTransactionDate)) {
      latestTransactionDate = transaction.date;
    }
  }
}
