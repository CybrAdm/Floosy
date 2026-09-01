import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:flosy/data/user_data_repository.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/data/auth_errors.dart';
import 'package:flosy/firebase_options.dart';
import 'package:flosy/biometric_service.dart';
import '../../local_storage.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';

class CurrencyCubit extends Cubit<CurrencyState> {
  CurrencyCubit() : super(const UsdCurrency()) {
    _loadSaved();
  }

  void _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('currency');
    if (saved != null) {
      emit(_fromcode(saved));
    }
  }

  void changecurrency(CurrencyState currency) async {
    emit(currency);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('currency', currency.code);
  }

  CurrencyState _fromcode(String code) {
    switch (code.toLowerCase()) {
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
      if (limit <= 0) {
        _emitState(0, 0);
        return;
      }
      _emitState(limit, spent);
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
    if (limit <= 0) {
      _emitState(0, 0);
      await _persist(0, 0);
      return;
    }
    _emitState(limit, state.spent);
    await _persist(limit, state.spent);
  }

  void addExpense(double amount) {
    applyExpenseDelta(amount);
  }

  void applyExpenseDelta(double delta) {
    if (state.budgetLimit <= 0) return;
    var newSpent = state.spent + delta;
    if (newSpent < 0) newSpent = 0;
    _emitState(state.budgetLimit, newSpent);
    _persist(state.budgetLimit, newSpent);
  }

  void applyTransactionChange({
    TransactionModel? before,
    TransactionModel? after,
  }) {
    double delta = 0;
    if (before?.type == TransactionType.expense) {
      delta -= before!.amount;
    }
    if (after?.type == TransactionType.expense) {
      delta += after!.amount;
    }
    if (delta != 0) applyExpenseDelta(delta);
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

    final firebaseName = FirebaseAuth.instance.currentUser?.displayName?.trim();
    String? cloudName;
    try {
      cloudName = await _repository.fetchCloudProfileName();
    } catch (_) {}
    final localName = await _repository.loadLocalProfileName(uid);

    final name =
        _firstName([cloudName, firebaseName, localName]) ?? 'My Wallet';
    var imageBytes = await _repository.loadLocalProfileImage(uid);

    if (isClosed) return;
    emit(ProfileState(name: name, imageBytes: imageBytes));

    if (name != 'My Wallet') {
      await _persistName(name);
    }

    Uint8List? cloudImage;
    try {
      cloudImage = await _repository.fetchCloudProfileImage();
    } catch (_) {}

    if (cloudImage != null && cloudImage.isNotEmpty) {
      await _repository.saveLocalProfileImage(uid, cloudImage);
      if (!isClosed) {
        emit(ProfileState(name: name, imageBytes: cloudImage));
      }
    } else if (imageBytes != null && imageBytes.isNotEmpty) {
      try {
        await _repository.saveCloudProfileImage(imageBytes);
      } catch (_) {}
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

  Future<void> pickAndUpdateImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 400,
      maxHeight: 400,
      imageQuality: 70,
    );
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.isEmpty) return;
    emit(state.copyWith(imageBytes: bytes));
    final uid = _currentUid ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    await _repository.saveLocalProfileImage(uid, bytes);
    try {
      await _repository.saveCloudProfileImage(bytes);
    } catch (_) {}
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null || email.isEmpty) return 'authInternalError';
    final next = newPassword.trim();
    if (next.length < 6) return 'authWeakPassword';
    if (currentPassword == next) return null;

    try {
      final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
      final signIn = await http
          .post(
            Uri.parse(
              'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': currentPassword,
              'returnSecureToken': true,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final signInDecoded = jsonDecode(signIn.body);
      final signInBody = signInDecoded is Map<String, dynamic>
          ? signInDecoded
          : <String, dynamic>{};
      if (signIn.statusCode != 200) {
        final errorObj = signInBody['error'];
        final message =
            (errorObj is Map ? errorObj['message'] : null)
                ?.toString()
                .toLowerCase() ??
            '';
        if (message.contains('invalid_password') ||
            message.contains('invalid-password') ||
            message.contains('email_not_found') ||
            message.contains('invalid_login') ||
            message.contains('invalid-credential')) {
          return 'wrongCurrentPassword';
        }
        return 'authInternalError';
      }

      final idToken = signInBody['idToken'] as String?;
      if (idToken == null || idToken.isEmpty) return 'authInternalError';

      final response = await http
          .post(
            Uri.parse(
              'https://identitytoolkit.googleapis.com/v1/accounts:update?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'idToken': idToken,
              'password': next,
              'returnSecureToken': true,
            }),
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        final body = response.body.toLowerCase();
        if (body.contains('invalid_password') ||
            body.contains('invalid-id-token') ||
            body.contains('credential_too_old')) {
          return 'wrongCurrentPassword';
        }
        if (body.contains('weak_password') || body.contains('weak-password')) {
          return 'authWeakPassword';
        }
        return 'authInternalError';
      }

      try {
        await BiometricService().saveCredentials(email: email, password: next);
      } catch (_) {}
      return null;
    } on TimeoutException {
      return 'authTimeout';
    } catch (e) {
      final key = authErrorKey(e);
      if (key == 'authWrongCredentials') return 'wrongCurrentPassword';
      return key;
    }
  }

  Future<String?> deleteAccount({required String password}) async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    if (user == null || email == null || email.isEmpty) {
      return 'authInternalError';
    }
    final trimmed = password.trim();
    if (trimmed.isEmpty) return 'wrongCurrentPassword';

    try {
      final apiKey = DefaultFirebaseOptions.currentPlatform.apiKey;
      final signIn = await http
          .post(
            Uri.parse(
              'https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': trimmed,
              'returnSecureToken': true,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final signInBody = jsonDecode(signIn.body) as Map<String, dynamic>;
      if (signIn.statusCode != 200) {
        final message = (signInBody['error']?['message'] as String? ?? '')
            .toLowerCase();
        if (message.contains('invalid_password') ||
            message.contains('invalid-password') ||
            message.contains('email_not_found') ||
            message.contains('invalid_login')) {
          return 'wrongCurrentPassword';
        }
        return 'authInternalError';
      }

      final idToken = signInBody['idToken'] as String?;
      if (idToken == null || idToken.isEmpty) return 'authInternalError';

      final uid = user.uid;
      try {
        await _repository.deleteAllUserData().timeout(
          const Duration(seconds: 15),
        );
      } catch (_) {}
      await _repository.clearLocalUserData(uid);

      final deleted = await http
          .post(
            Uri.parse(
              'https://identitytoolkit.googleapis.com/v1/accounts:delete?key=$apiKey',
            ),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'idToken': idToken}),
          )
          .timeout(const Duration(seconds: 15));

      if (deleted.statusCode != 200) {
        try {
          await user.delete();
        } catch (e) {
          return authErrorKey(e);
        }
      }

      try {
        await FirebaseAuth.instance.signOut();
      } catch (_) {}
      await LocalStorageService.clear();
      await BiometricService().clearCredentials();
      onLoggedOut();
      return null;
    } on TimeoutException {
      return 'authTimeout';
    } catch (e) {
      return authErrorKey(e);
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    await LocalStorageService.setLoggedIn(false);
    await LocalStorageService.clear();
    onLoggedOut();
  }

  Future<bool> contactSupport() async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'zakariamohey3@gmail.com',
      query: 'subject=Support Request',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    } catch (_) {
      return false;
    }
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
