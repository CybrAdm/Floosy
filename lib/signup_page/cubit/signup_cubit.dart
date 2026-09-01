import 'package:flosy/local_storage.dart';
import 'package:flosy/login_page/cubit/login_cubit.dart';
import 'package:flosy/data/auth_errors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'signup_state.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SignupCubit extends Cubit<SignupState> {
  bool obscurePassword = true;
  bool invalidEmail = false;
  bool emptyFeilds = false;
  bool isLoading = false;
  String? errorMessage;

  SignupCubit() : super(SignupInitial());

  void _emitChange() {
    emit(
      SignupChange(
        obscurePassword: obscurePassword,
        emptyFeilds: emptyFeilds,
        invalidEmail: invalidEmail,
        isLoading: isLoading,
      ),
    );
  }

  void changeVisibility() {
    obscurePassword = !obscurePassword;
    _emitChange();
  }

  void checkEmail(String email) {
    invalidEmail = email.trim().isNotEmpty && !isValidEmail(email);
    _emitChange();
  }

  void checkEmptyFields({
    required String name,
    required String email,
    required String password,
  }) {
    emptyFeilds =
        name.trim().isEmpty || email.trim().isEmpty || password.trim().isEmpty;
    _emitChange();
  }

  void liveValidate({
    required String name,
    required String email,
    required String password,
  }) {
    final stillEmpty =
        name.trim().isEmpty || email.trim().isEmpty || password.trim().isEmpty;
    if (emptyFeilds && !stillEmpty) {
      emptyFeilds = false;
    }
    final nowValidOrEmpty = email.trim().isEmpty || isValidEmail(email);
    if (invalidEmail && nowValidOrEmpty) {
      invalidEmail = false;
    }
    _emitChange();
  }

  Future<bool> signUpWithFirebase({
    required String name,
    required String email,
    required String password,
  }) async {
    errorMessage = null;
    emptyFeilds =
        name.trim().isEmpty || email.trim().isEmpty || password.trim().isEmpty;
    invalidEmail = email.trim().isNotEmpty && !isValidEmail(email);

    if (emptyFeilds || invalidEmail) {
      _emitChange();
      return false;
    }

    isLoading = true;
    _emitChange();

    try {
      final credential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: email.trim(),
            password: password.trim(),
          );

      await credential.user?.updateDisplayName(name.trim());
      await LocalStorageService.setLoggedIn(true);

      isLoading = false;
      _emitChange();
      return true;
    } on FirebaseAuthException catch (e) {
      isLoading = false;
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
