import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  TransactionCubit() : super(TransactionState());

  void showAll() {
    emit(state.copyWith(filter: TransactionFilter.all));
  }

  void showIncome() {
    emit(state.copyWith(filter: TransactionFilter.income));
  }

  void showExpense() {
    emit(state.copyWith(filter: TransactionFilter.expense));
  }

  void setQuery(String query) {
    emit(state.copyWith(query: query));
  }

  void setCategory(String? category) {
    emit(state.copyWith(category: category, clearCategory: category == null));
  }

  void setDate(DateTime? date) {
    emit(state.copyWith(date: date, clearDate: date == null));
  }
}
