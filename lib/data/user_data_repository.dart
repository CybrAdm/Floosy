import 'dart:convert';
import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flosy/add_transctions/expense_category.dart';
import 'package:flosy/data/transaction_model.dart';

class UserDataRepository {
  static const _legacyTransactionsKey = 'transactions';
  static const _legacyBudgetLimitKey = 'budget_limit';
  static const _legacyBudgetSpentKey = 'budget_spent';

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  DocumentReference<Map<String, dynamic>>? _userDoc() {
    final uid = _uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>>? _transactionsCol() {
    return _userDoc()?.collection('transactions');
  }

  String _transactionsKey(String uid) => 'transactions_$uid';
  String _budgetLimitKey(String uid) => 'budget_limit_$uid';
  String _budgetSpentKey(String uid) => 'budget_spent_$uid';

  TransactionModel transactionFromMap(Map<String, dynamic> map) {
    final type = TransactionType.values.byName(map['type'] as String);
    return TransactionModel.fromJson(
      map,
      icon: iconForCategory(map['category'] as String, type),
    );
  }

  Future<List<TransactionModel>> loadLocalTransactions(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final scoped = _decodeTransactions(prefs.getString(_transactionsKey(uid)));
    if (scoped.isNotEmpty) return scoped;
    return _decodeTransactions(prefs.getString(_legacyTransactionsKey));
  }

  List<TransactionModel> _decodeTransactions(String? raw) {
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.map((item) {
      return transactionFromMap(Map<String, dynamic>.from(item as Map));
    }).toList();
  }

  Future<void> saveLocalTransactions(
    String uid,
    List<TransactionModel> transactions,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _transactionsKey(uid),
      jsonEncode(transactions.map((item) => item.toJson()).toList()),
    );
    await prefs.remove(_legacyTransactionsKey);
  }

  Future<List<TransactionModel>> fetchCloudTransactions() async {
    final col = _transactionsCol();
    if (col == null) return [];
    final snapshot = await col.get();
    return snapshot.docs.map((doc) {
      final data = Map<String, dynamic>.from(doc.data());
      data['id'] = data['id'] ?? doc.id;
      return transactionFromMap(data);
    }).toList();
  }

  Future<void> saveCloudTransactions(
    List<TransactionModel> transactions,
  ) async {
    final col = _transactionsCol();
    if (col == null || transactions.isEmpty) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final transaction in transactions) {
      batch.set(col.doc(transaction.id), transaction.toJson());
    }
    await batch.commit();
  }

  Future<void> upsertCloudTransaction(TransactionModel transaction) async {
    final col = _transactionsCol();
    if (col == null) return;
    await col.doc(transaction.id).set(transaction.toJson());
  }

  Future<void> deleteCloudTransaction(String id) async {
    final col = _transactionsCol();
    if (col == null) return;
    await col.doc(id).delete();
  }

  Future<void> deleteAllUserData() async {
    final uid = _uid;
    final doc = _userDoc();
    final col = _transactionsCol();
    if (uid == null || doc == null) return;
    if (col != null) {
      final snapshot = await col.get();
      final batch = FirebaseFirestore.instance.batch();
      for (final item in snapshot.docs) {
        batch.delete(item.reference);
      }
      await batch.commit();
    }
    await doc.delete();
  }

  List<TransactionModel> mergeTransactions(
    List<TransactionModel> first,
    List<TransactionModel> second,
  ) {
    final byId = <String, TransactionModel>{};
    for (final transaction in [...first, ...second]) {
      final existing = byId[transaction.id];
      if (existing == null || transaction.date.isAfter(existing.date)) {
        byId[transaction.id] = transaction;
      }
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return merged;
  }

  Future<({double limit, double spent})> loadLocalBudget(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final limit =
        prefs.getDouble(_budgetLimitKey(uid)) ??
        prefs.getDouble(_legacyBudgetLimitKey) ??
        0;
    final spent =
        prefs.getDouble(_budgetSpentKey(uid)) ??
        prefs.getDouble(_legacyBudgetSpentKey) ??
        0;
    return (limit: limit, spent: spent);
  }

  Future<void> saveLocalBudget(String uid, double limit, double spent) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_budgetLimitKey(uid), limit);
    await prefs.setDouble(_budgetSpentKey(uid), spent);
  }

  Future<({double limit, double spent})?> fetchCloudBudget() async {
    final doc = _userDoc();
    if (doc == null) return null;
    final snapshot = await doc.get();
    if (!snapshot.exists) return null;
    final data = snapshot.data();
    if (data == null) return null;
    return (
      limit: (data['budgetLimit'] as num?)?.toDouble() ?? 0,
      spent: (data['budgetSpent'] as num?)?.toDouble() ?? 0,
    );
  }

  Future<void> saveCloudBudget(double limit, double spent) async {
    final doc = _userDoc();
    if (doc == null) return;
    await doc.set({
      'budgetLimit': limit,
      'budgetSpent': spent,
    }, SetOptions(merge: true));
  }

  String _profileNameKey(String uid) => 'profile_name_$uid';

  Future<String?> loadLocalProfileName(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_profileNameKey(uid)) ??
        prefs.getString('profile_name');
  }

  Future<void> saveLocalProfileName(String uid, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileNameKey(uid), name);
    await prefs.setString('profile_name', name);
  }

  Future<String?> fetchCloudProfileName() async {
    final doc = _userDoc();
    if (doc == null) return null;
    final snapshot = await doc.get();
    if (!snapshot.exists) return null;
    final name = snapshot.data()?['profileName'] as String?;
    if (name == null || name.trim().isEmpty) return null;
    return name.trim();
  }

  Future<void> saveCloudProfileName(String name) async {
    final doc = _userDoc();
    if (doc == null) return;
    await doc.set({'profileName': name}, SetOptions(merge: true));
  }

  String _profileImageKey(String uid) => 'profile_image_b64_$uid';

  Future<Uint8List?> loadLocalProfileImage(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final saved =
        prefs.getString(_profileImageKey(uid)) ??
        prefs.getString('profile_image_b64');
    if (saved != null && saved.isNotEmpty) {
      try {
        final bytes = base64Decode(saved);
        if (bytes.isNotEmpty) return bytes;
      } catch (_) {}
    }
    return null;
  }

  Future<void> saveLocalProfileImage(String uid, Uint8List bytes) async {
    if (bytes.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileImageKey(uid), base64Encode(bytes));
  }

  Future<Uint8List?> fetchCloudProfileImage() async {
    final doc = _userDoc();
    if (doc == null) return null;
    final snapshot = await doc.get();
    if (!snapshot.exists) return null;
    final raw = snapshot.data()?['profileImageB64'] as String?;
    if (raw == null || raw.isEmpty) return null;
    try {
      final bytes = base64Decode(raw);
      return bytes.isEmpty ? null : bytes;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCloudProfileImage(Uint8List bytes) async {
    final doc = _userDoc();
    if (doc == null || bytes.isEmpty) return;
    await doc.set({
      'profileImageB64': base64Encode(bytes),
    }, SetOptions(merge: true));
  }

  Future<void> clearLocalUserData(String uid) async {}
}
