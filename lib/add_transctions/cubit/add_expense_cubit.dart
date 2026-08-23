import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'add_expense_state.dart';

class AddExpenseCubit extends Cubit<AddExpenseState> {
  AddExpenseCubit({
    required this.homeCubit,
    required this.budgetCubit,
  }) : super(AddExpenseState.initial());

  final HomeCubit homeCubit;
  final BudgetCubit budgetCubit;

  void typeChanged(TransactionType type) {
    if (state.type == type) return;
    emit(state.copyWith(
      type: type,
      clearCategory: true,
      clearError: true,
    ));
  }

  void amountChanged(String rawValue) {
    final parsed = double.tryParse(rawValue.trim()) ?? 0.0;
    emit(state.copyWith(amount: parsed, clearError: true));
  }

  void titleChanged(String value) {
    emit(state.copyWith(title: value, clearError: true));
  }

  void dateChanged(DateTime date) {
    emit(state.copyWith(date: date));
  }

  void categorySelected(int index) {
    if (state.selectedCategoryIndex == index) {
      emit(state.copyWith(clearCategory: true));
    } else {
      emit(state.copyWith(selectedCategoryIndex: index, clearError: true));
    }
  }

  Future<void> submit() async {
    if (!state.isValid) {
      emit(state.copyWith(
        status: AddExpenseStatus.failure,
        errorMessage: 'expenseValidation',
      ));
      return;
    }

    emit(state.copyWith(status: AddExpenseStatus.submitting, clearError: true));

    try {
      final category = state.categories[state.selectedCategoryIndex!];
      await homeCubit.addTransaction(
        TransactionModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: state.title.trim(),
          amount: state.amount,
          type: state.type,
          category: category.name,
          icon: category.icon,
          date: state.date,
        ),
      );
      if (state.type == TransactionType.expense) {
        budgetCubit.addExpense(state.amount);
      }
      emit(state.copyWith(status: AddExpenseStatus.success));
    } catch (e) {
      emit(state.copyWith(
        status: AddExpenseStatus.failure,
        errorMessage: 'expenseError',
      ));
    }
  }

  void reset() {
    emit(AddExpenseState.initial());
  }
}
