import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'add_expense_state.dart';
import '../expense_category.dart';

class AddExpenseCubit extends Cubit<AddExpenseState> {
  AddExpenseCubit({
    required this.homeCubit,
    required this.budgetCubit,
    this.existing,
  }) : super(_stateFrom(existing));

  final HomeCubit homeCubit;
  final BudgetCubit budgetCubit;
  final TransactionModel? existing;

  static AddExpenseState _stateFrom(TransactionModel? existing) {
    if (existing == null) return AddExpenseState.initial();
    final cats = categoriesFor(existing.type);
    final idx = cats.indexWhere(
      (item) => item.name.toLowerCase() == existing.category.toLowerCase(),
    );
    return AddExpenseState(
      type: existing.type,
      amount: existing.amount,
      title: existing.title,
      date: existing.date,
      selectedCategoryIndex: idx >= 0 ? idx : null,
      editingId: existing.id,
    );
  }

  void typeChanged(TransactionType type) {
    if (state.type == type) return;
    emit(state.copyWith(type: type, clearCategory: true, clearError: true));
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
      emit(
        state.copyWith(
          status: AddExpenseStatus.failure,
          errorMessage: 'expenseValidation',
        ),
      );
      return;
    }

    emit(state.copyWith(status: AddExpenseStatus.submitting, clearError: true));

    try {
      final category = state.categories[state.selectedCategoryIndex!];
      final transaction = TransactionModel(
        id: state.editingId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: state.title.trim(),
        amount: state.amount,
        type: state.type,
        category: category.name,
        icon: category.icon,
        date: state.date,
      );
      if (state.isEditing) {
        await homeCubit.updateTransaction(transaction);
        budgetCubit.applyTransactionChange(
          before: existing,
          after: transaction,
        );
      } else {
        await homeCubit.addTransaction(transaction);
        if (transaction.type == TransactionType.expense) {
          budgetCubit.addExpense(transaction.amount);
        }
      }
      emit(
        state.copyWith(
          status: AddExpenseStatus.success,
          savedTransaction: transaction,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: AddExpenseStatus.failure,
          errorMessage: 'expenseError',
        ),
      );
    }
  }

  void reset() {
    emit(AddExpenseState.initial());
  }
}
