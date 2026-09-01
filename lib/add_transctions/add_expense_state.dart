import 'package:flosy/data/transaction_model.dart';
import 'expense_category.dart';

enum AddExpenseStatus { initial, submitting, success, failure }

class AddExpenseState {
  final TransactionType type;
  final double amount;
  final String title;
  final DateTime date;
  final int? selectedCategoryIndex;
  final String? editingId;
  final AddExpenseStatus status;
  final String? errorMessage;
  final TransactionModel? savedTransaction;

  const AddExpenseState({
    this.type = TransactionType.expense,
    this.amount = 0.0,
    this.title = '',
    required this.date,
    this.selectedCategoryIndex,
    this.editingId,
    this.status = AddExpenseStatus.initial,
    this.errorMessage,
    this.savedTransaction,
  });

  factory AddExpenseState.initial() => AddExpenseState(
        date: DateTime.now(),
      );

  List<TransactionCategory> get categories => categoriesFor(type);

  bool get isValid =>
      amount > 0 &&
      title.trim().isNotEmpty &&
      selectedCategoryIndex != null &&
      selectedCategoryIndex! >= 0 &&
      selectedCategoryIndex! < categories.length;

  bool get isEditing => editingId != null;

  AddExpenseState copyWith({
    TransactionType? type,
    double? amount,
    String? title,
    DateTime? date,
    int? selectedCategoryIndex,
    String? editingId,
    bool clearCategory = false,
    AddExpenseStatus? status,
    String? errorMessage,
    bool clearError = false,
    TransactionModel? savedTransaction,
  }) {
    return AddExpenseState(
      type: type ?? this.type,
      amount: amount ?? this.amount,
      title: title ?? this.title,
      date: date ?? this.date,
      selectedCategoryIndex: clearCategory
          ? null
          : (selectedCategoryIndex ?? this.selectedCategoryIndex),
      editingId: editingId ?? this.editingId,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      savedTransaction: savedTransaction ?? this.savedTransaction,
    );
  }
}