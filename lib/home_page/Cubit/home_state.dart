import 'package:flosy/data/transaction_model.dart';

abstract class HomeState {}

class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<TransactionModel> transactions;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  HomeLoaded({
    required this.transactions,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });


  HomeLoaded copyWith({
    List<TransactionModel>? transactions,
    double? totalIncome,
    double? totalExpense,
    double? balance,
  }) {
    return HomeLoaded(
      transactions: transactions ?? this.transactions,
      totalIncome: totalIncome ?? this.totalIncome,
      totalExpense: totalExpense ?? this.totalExpense,
      balance: balance ?? this.balance,
    );
  }
}

class HomeError extends HomeState {
  final String message;

  HomeError(this.message);
}
