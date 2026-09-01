enum TransactionFilter {
  all,
  income,
  expense,
}

class TransactionState {
  final TransactionFilter filter;
  final String query;
  final String? category;
  final DateTime? date;

  TransactionState({
    this.filter = TransactionFilter.all,
    this.query = '',
    this.category,
    this.date,
  });

  TransactionState copyWith({
    TransactionFilter? filter,
    String? query,
    String? category,
    bool clearCategory = false,
    DateTime? date,
    bool clearDate = false,
  }) {
    return TransactionState(
      filter: filter ?? this.filter,
      query: query ?? this.query,
      category: clearCategory ? null : (category ?? this.category),
      date: clearDate ? null : (date ?? this.date),
    );
  }
}
