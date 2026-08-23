enum TransactionFilter {
  all,
  income,
  expense,
}

class TransactionState {
  final TransactionFilter filter;

  TransactionState({
    this.filter = TransactionFilter.all,
  });

  TransactionState copyWith({
    TransactionFilter? filter,
  }) {
    return TransactionState(
      filter: filter ?? this.filter,
    );
  }
}
