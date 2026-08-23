import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flosy/data/user_data_repository.dart';
import 'settings_state.dart';


class CurrencyCubit extends Cubit<CurrencyState>{
CurrencyCubit():super(const UsdCurrency()){
  _loadSaved();
}
void _loadSaved() async{
final prefs=await SharedPreferences.getInstance();
final saved =prefs.getString('currency');
if(saved!=null){
  emit(_fromcode(saved));
}
}
void changecurrency(CurrencyState currency) async{
  emit(currency);
final prefs=await SharedPreferences.getInstance();
await prefs.setString('currency',currency.code);
}
CurrencyState _fromcode(String code){
switch(code.toLowerCase()){
  case 'egp':
  return const EgyCurrency();
  case 'eur':
  return const EurCurrency();
default:
return const UsdCurrency();
}
}
}



class LanguageCubit extends Cubit<LanguageState> {
  LanguageCubit() : super(const EnglishLanguage()) {
    _loadSaved();
  }

  void _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('language');
    if (saved != null) {
      emit(_fromcode(saved));
    }
  }

  void changelanguage(LanguageState language) async {
    emit(language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language.code);
  }

  LanguageState _fromcode(String code) {
    switch (code) {
      case 'ar':
        return const ArabicLanguage();
      default:
        return const EnglishLanguage();
    }
  }
}
class BudgetCubit extends Cubit<BudgetState> {
  static const double warningThreshold = 0.8;

  BudgetCubit({UserDataRepository? repository})
      : _repository = repository ?? UserDataRepository(),
        super(const BudgetNormal(budgetLimit: 0, spent: 0));

  final UserDataRepository _repository;
  String? _currentUid;

  Future<void> loadForUser(String uid) async {
    _currentUid = uid;
    try {
      final local = await _repository.loadLocalBudget(uid);
      var limit = local.limit;
      var spent = local.spent;
      try {
        final cloud = await _repository.fetchCloudBudget();
        if (cloud != null) {
          if (cloud.limit > 0) limit = cloud.limit;
          if (cloud.spent > 0 || cloud.limit > 0) spent = cloud.spent;
        }
      } catch (_) {}
      _emitState(limit, spent);
      await _persist(limit, spent);
    } catch (_) {
      _emitState(0, 0);
    }
  }

  void onLoggedOut() {
    if (_currentUid == null && state.budgetLimit == 0 && state.spent == 0) {
      return;
    }
    _currentUid = null;
    _emitState(0, 0);
  }

  void setBudgetLimit(double limit) async {
    _emitState(limit, state.spent);
    await _persist(limit, state.spent);
  }

  void addExpense(double amount) {
    final newSpent = state.spent + amount;
    _emitState(state.budgetLimit, newSpent);
    _persist(state.budgetLimit, newSpent);
  }

  void resetSpent() {
    _emitState(state.budgetLimit, 0);
    _persist(state.budgetLimit, 0);
  }

  Future<void> _persist(double limit, double spent) async {
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _repository.saveLocalBudget(uid, limit, spent);
    try {
      await _repository.saveCloudBudget(limit, spent);
    } catch (_) {}
  }

  void _emitState(double limit, double spent) {
    if (limit <= 0) {
      emit(BudgetNormal(budgetLimit: limit, spent: spent));
      return;
    }
    final ratio = spent / limit;
    if (ratio >= 1.0) {
      emit(BudgetExceeded(budgetLimit: limit, spent: spent));
    } else if (ratio >= warningThreshold) {
      emit(BudgetWarning(budgetLimit: limit, spent: spent));
    } else {
      emit(BudgetNormal(budgetLimit: limit, spent: spent));
    }
  }
}


class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit({UserDataRepository? repository})
      : _repository = repository ?? UserDataRepository(),
        super(const ProfileState(name: 'My Wallet'));

  final UserDataRepository _repository;
  String? _currentUid;

  Future<void> loadForUser(String uid) async {
    _currentUid = uid;
    try {
      await FirebaseAuth.instance.currentUser?.reload();
    } catch (_) {}

    final firebaseName =
        FirebaseAuth.instance.currentUser?.displayName?.trim();
    String? cloudName;
    try {
      cloudName = await _repository.fetchCloudProfileName();
    } catch (_) {}
    final localName = await _repository.loadLocalProfileName(uid);

    final name = _firstName([cloudName, firebaseName, localName]) ?? 'My Wallet';
    final prefs = await SharedPreferences.getInstance();
    final image = prefs.getString('profile_image');

    if (isClosed) return;
    emit(ProfileState(name: name, imagePath: image));

    if (name != 'My Wallet') {
      await _persistName(name);
    }
  }

  void onLoggedOut() {
    _currentUid = null;
    if (!isClosed) {
      emit(const ProfileState(name: 'My Wallet'));
    }
  }

  Future<void> reload() async {
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await loadForUser(uid);
  }

  Future<void> updateName(String name) async {
    final trimmed = name.trim().isEmpty ? 'My Wallet' : name.trim();
    emit(state.copyWith(name: trimmed));
    await _persistName(trimmed);
  }

  Future<void> updateImage(String path) async {
    emit(state.copyWith(imagePath: path));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image', path);
  }

  Future<void> _persistName(String name) async {
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _repository.saveLocalProfileName(uid, name);
    }
    try {
      await _repository.saveCloudProfileName(name);
    } catch (_) {}
    try {
      await FirebaseAuth.instance.currentUser?.updateDisplayName(name);
    } catch (_) {}
  }

  String? _firstName(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}

class ThemeCubit extends Cubit<bool> {
  ThemeCubit() : super(false) {
    _loadSaved();
  }

  void _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    emit(prefs.getBool('dark_mode') ?? false);
  }

  void setDarkMode(bool value) async {
    emit(value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }
}
