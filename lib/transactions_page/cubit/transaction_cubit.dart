import 'package:flutter_bloc/flutter_bloc.dart';
import 'transaction_state.dart';

class TransactionCubit extends Cubit<TransactionState> {
  TransactionCubit() : super(TransactionState());

  void showAll() {
    emit(
      state.copyWith(
        filter: TransactionFilter.all,
      ),
    );
  }

  void showIncome() {
    emit(
      state.copyWith(
        filter: TransactionFilter.income,
      ),
    );
  }

  void showExpense() {
    emit(
      state.copyWith(
        filter: TransactionFilter.expense,
      ),
    );
  }
}
