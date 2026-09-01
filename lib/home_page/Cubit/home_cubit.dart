import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/data/user_data_repository.dart';
import 'home_state.dart';
import '../../../data/transaction_model.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({UserDataRepository? repository})
      : _repository = repository ?? UserDataRepository(),
        super(HomeInitial());

  final UserDataRepository _repository;

  List<TransactionModel> _transactions = [];
  double _totalIncome = 0;
  double _totalExpense = 0;
  double _totalBalance = 0;
  bool _initialized = false;
  String? _currentUid;
  Future<void>? _loadFuture;

  Future<void> getTransactions() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      onLoggedOut();
      return;
    }
    await loadForUser(uid);
  }

  Future<void> loadForUser(String uid) {
    _loadFuture = _loadForUser(uid);
    return _loadFuture!;
  }

  Future<void> _loadForUser(String uid) async {
    emit(HomeLoading());
    _currentUid = uid;

    try {
      final local = await _repository.loadLocalTransactions(uid);
      var cloud = <TransactionModel>[];
      try {
        cloud = await _repository.fetchCloudTransactions();
      } catch (_) {
        cloud = [];
      }

      _transactions = _repository.mergeTransactions(local, cloud);
      _initialized = true;
      _recalculateTotals();
      if (isClosed) return;
      _emitLoaded();
      final cloudIds = cloud.map((item) => item.id).toSet();
      final needsUpload =
          _transactions.any((item) => !cloudIds.contains(item.id));
      await _save(fullCloudSync: needsUpload);
    } catch (e) {
      if (isClosed) return;
      emit(HomeError('Error Data Loading, Try Again'));
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    if (_loadFuture != null) {
      await _loadFuture;
    }
    if (!_initialized) {
      _transactions = [];
      _initialized = true;
    }

    _transactions = [
      transaction,
      ..._transactions.where((item) => item.id != transaction.id),
    ];
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _recalculateTotals();
    _emitLoaded();
    await _save(added: transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    if (_loadFuture != null) {
      await _loadFuture;
    }
    _transactions = [
      transaction,
      ..._transactions.where((item) => item.id != transaction.id),
    ];
    _transactions.sort((a, b) => b.date.compareTo(a.date));
    _recalculateTotals();
    _emitLoaded();
    await _save(added: transaction);
  }

  Future<void> deleteTransaction(String id) async {
    if (_loadFuture != null) {
      await _loadFuture;
    }
    _transactions = _transactions.where((item) => item.id != id).toList();
    _recalculateTotals();
    _emitLoaded();
    await _save(deletedId: id);
  }

  void onLoggedOut() {
    if (_currentUid == null && !_initialized && _transactions.isEmpty) {
      return;
    }
    _currentUid = null;
    _initialized = false;
    _transactions = [];
    _recalculateTotals();
    if (!isClosed) emit(HomeInitial());
  }

  Future<void> _save({
    TransactionModel? added,
    String? deletedId,
    bool fullCloudSync = false,
  }) async {
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await _repository.saveLocalTransactions(uid, _transactions);

    try {
      if (deletedId != null) {
        await _repository.deleteCloudTransaction(deletedId);
      }
      if (added != null) {
        await _repository.upsertCloudTransaction(added);
      } else if (fullCloudSync) {
        await _repository.saveCloudTransactions(_transactions);
      }
    } catch (_) {}
  }

  void _recalculateTotals() {
    _totalIncome = 0;
    _totalExpense = 0;
    for (var t in _transactions) {
      if (t.type == TransactionType.income) {
        _totalIncome += t.amount;
      } else if (t.type == TransactionType.expense) {
        _totalExpense += t.amount;
      }
    }
    _totalBalance = _totalIncome - _totalExpense;
  }

  void _emitLoaded() {
    emit(HomeLoaded(
      transactions: List<TransactionModel>.from(_transactions),
      totalIncome: _totalIncome,
      totalExpense: _totalExpense,
      balance: _totalBalance,
    ));
  }
}