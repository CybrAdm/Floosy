import 'package:flosy/local_storage.dart';
import 'package:flosy/data/auth_errors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'login_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

bool isValidEmail(String email) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
}

class LoginCubit extends Cubit<LoginState> {
  bool obscurePassword = true;
  bool invalidEmail = false;
  bool emptyFields = false;
  bool isLoading = false;
  String? errorMessage;

  LoginCubit() : super(LoginInitial());

  void _emitChange() {
    emit(LoginChange(
      obscurePassword: obscurePassword,
      emptyFields: emptyFields,
      invalidEmail: invalidEmail,
      isLoading: isLoading,
    ));
  }

  void changeVisibility() {
    obscurePassword = !obscurePassword;
    _emitChange();
  }

  void checkEmptyFields({required String email, required String password}) {
    emptyFields = email.trim().isEmpty || password.trim().isEmpty;
    _emitChange();
  }

  void checkEmail(String email) {
    invalidEmail = email.trim().isNotEmpty && !isValidEmail(email);
    _emitChange();
  }

  void liveValidate({required String email, required String password}) {
    final stillEmpty = email.trim().isEmpty || password.trim().isEmpty;
    if (emptyFields && !stillEmpty) {
      emptyFields = false;
    }
    final nowValidOrEmpty = email.trim().isEmpty || isValidEmail(email);
    if (invalidEmail && nowValidOrEmpty) {
      invalidEmail = false;
    }
    _emitChange();
  }

  Future<bool> loginWithFirebase({
    required String email,
    required String password,
  }) async {
    errorMessage = null;
    emptyFields = email.trim().isEmpty || password.trim().isEmpty;
    invalidEmail = email.trim().isNotEmpty && !isValidEmail(email);

    if (emptyFields || invalidEmail) {
      _emitChange();
      return false;
    }

    isLoading = true;
    _emitChange();

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      // حفظ حالة الدخول محلياً لتفعيل البصمة
      await LocalStorageService.setLoggedIn(true);

      isLoading = false;
      _emitChange();
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      errorMessage = loginErrorKey(e);
      _emitChange();
      return false;
    } catch (e) {
      isLoading = false;
      errorMessage = loginErrorKey(e);
      _emitChange();
      return false;
    }
  }

  Future<bool> sendPasswordReset({required String email}) async {
    errorMessage = null;
    if (email.trim().isEmpty || !isValidEmail(email)) {
      invalidEmail = true;
      _emitChange();
      return false;
    }

    invalidEmail = false;
    isLoading = true;
    _emitChange();

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email.trim(),
      );
      isLoading = false;
      _emitChange();
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
      if (e.code == 'user-not-found') {
        _emitChange();
        return true;
      }
      errorMessage = authErrorKey(e);
      _emitChange();
      return false;
    } catch (e) {
      isLoading = false;
      errorMessage = authErrorKey(e);
      _emitChange();
      return false;
    }
  }
}