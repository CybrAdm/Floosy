abstract class LoginState {}

class LoginInitial extends LoginState {}

class LoginChange extends LoginState {
  final bool obscurePassword;
  final bool emptyFields;
  final bool invalidEmail;
  final bool isLoading;

  LoginChange({
    required this.obscurePassword,
    required this.emptyFields,
    required this.invalidEmail,
    this.isLoading = false,
  });
}
