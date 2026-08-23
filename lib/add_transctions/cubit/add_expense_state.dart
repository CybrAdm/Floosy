import 'package:flosy/data/transaction_model.dart';
import '../expense_category.dart';

enum AddExpenseStatus { initial, submitting, success, failure }

class AddExpenseState {
  final TransactionType type;
  final double amount;
  final String title;
  final DateTime date;
  final int? selectedCategoryIndex;
  final AddExpenseStatus status;
  final String? errorMessage;

  const AddExpenseState({
    this.type = TransactionType.expense,
    this.amount = 0.0,
    this.title = '',
    required this.date,
    this.selectedCategoryIndex,
    this.status = AddExpenseStatus.initial,
    this.errorMessage,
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

  AddExpenseState copyWith({
    TransactionType? type,
    double? amount,
    String? title,
    DateTime? date,
    int? selectedCategoryIndex,
    bool clearCategory = false,
    AddExpenseStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AddExpenseState(
      type: type ?? this.type,
      amount: amount ?? this.amount,
      title: title ?? this.title,
      date: date ?? this.date,
      selectedCategoryIndex: clearCategory
          ? null
          : (selectedCategoryIndex ?? this.selectedCategoryIndex),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}
