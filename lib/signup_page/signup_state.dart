abstract class SignupState {}

class SignupInitial extends SignupState {}

class SignupChange extends SignupState {
  final bool obscurePassword;
  final bool emptyFeilds;
  final bool invalidEmail;
  final bool isLoading;

  SignupChange({
    required this.obscurePassword,
    required this.emptyFeilds,
    required this.invalidEmail,
    this.isLoading = false,
  });
}
