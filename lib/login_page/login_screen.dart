import 'package:flosy/signup_page/signup_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flosy/login_page/cubit/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/login_page/cubit/login_cubit.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/biometric_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<LoginCubit>();
    final t = appTranslations[context.read<LanguageCubit>().state.code]!;

    final success = await cubit.loginWithFirebase(
      email: emailController.text,
      password: passwordController.text,
    );

    if (!context.mounted || success) return;

    if (cubit.emptyFields || cubit.invalidEmail) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t[cubit.errorMessage] ?? t['authInternalError']!),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _forgotPassword(
    BuildContext context,
    Map<String, String> t,
  ) async {
    final cubit = context.read<LoginCubit>();
    final sent = await cubit.sendPasswordReset(email: emailController.text);
    if (!context.mounted) return;

    if (sent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t['resetEmailSent']!),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    if (cubit.invalidEmail) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t[cubit.errorMessage] ?? t['resetEmailError']!),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _loginWithBiometrics(BuildContext context) async {
    final t = appTranslations[context.read<LanguageCubit>().state.code]!;
    final biometric = BiometricService();

    if (!await biometric.hasLocalLogin()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t['biometricNeedLogin']!),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!await biometric.canUseBiometrics()) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t['biometricUnavailable']!),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final authenticated = await biometric.authenticate(
      reason: t['biometricReason']!,
    );
    if (!context.mounted) return;

    if (!authenticated) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t['biometricFailed']!),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (FirebaseAuth.instance.currentUser != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t['biometricSuccess']!),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t['biometricSessionExpired']!),
        backgroundColor: Colors.orange,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(),
      child: Builder(
        builder: (context) {
          return BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, langState) {
              final t = appTranslations[langState.code]!;
              final isDark = context.watch<ThemeCubit>().state;

              final backgroundColor = isDark
                  ? const Color(0xFF121212)
                  : AppColors.background;
              final textColor = isDark ? Colors.white : Colors.black;
              final subTextColor = isDark ? Colors.grey : Colors.grey.shade600;
              final fieldFillColor = isDark
                  ? const Color(0xFF2C2C2C)
                  : Colors.white;
              final buttonBgColor = isDark ? Colors.white : AppColors.primary;
              final buttonTextColor = isDark ? Colors.black : Colors.white;

              return Scaffold(
                backgroundColor: backgroundColor,
                body: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 40),
                          Text(
                            t['welcomeBack']!,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Sora',
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            t['emailAddress']!,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: 'Sora',
                            ),
                            onChanged: (value) {
                              context.read<LoginCubit>().liveValidate(
                                email: value,
                                password: passwordController.text,
                              );
                            },
                            decoration: InputDecoration(
                              hintText: t['enterYourEmail']!,
                              hintStyle: TextStyle(color: subTextColor),
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: subTextColor,
                              ),
                              filled: true,
                              fillColor: fieldFillColor,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.transparent
                                      : Colors.grey.shade300,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              if (state is LoginChange && state.invalidEmail) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        t['invalidGmail']!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                          const SizedBox(height: 15),
                          Text(
                            t['password']!,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              final obscurePassword = state is LoginChange
                                  ? state.obscurePassword
                                  : context.read<LoginCubit>().obscurePassword;
                              return TextField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                style: TextStyle(
                                  color: textColor,
                                  fontFamily: 'Sora',
                                ),
                                onChanged: (value) {
                                  context.read<LoginCubit>().liveValidate(
                                    email: emailController.text,
                                    password: value,
                                  );
                                },
                                decoration: InputDecoration(
                                  hintText: t['enterYourPassword']!,
                                  hintStyle: TextStyle(color: subTextColor),
                                  prefixIcon: Icon(
                                    Icons.lock_outline,
                                    color: subTextColor,
                                  ),
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      obscurePassword
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      color: subTextColor,
                                    ),
                                    onPressed: () {
                                      context
                                          .read<LoginCubit>()
                                          .changeVisibility();
                                    },
                                  ),
                                  filled: true,
                                  fillColor: fieldFillColor,
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: isDark
                                          ? Colors.transparent
                                          : Colors.grey.shade300,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: isDark
                                          ? Colors.white
                                          : AppColors.primary,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: BlocBuilder<LoginCubit, LoginState>(
                              builder: (context, state) {
                                final isLoading =
                                    state is LoginChange && state.isLoading;
                                return TextButton(
                                  onPressed: isLoading
                                      ? null
                                      : () => _forgotPassword(context, t),
                                  child: Text(
                                    t['forgotPassword']!,
                                    style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              if (state is LoginChange && state.emptyFields) {
                                return Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.red.shade200,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          t['fillAllFields']!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: BlocBuilder<LoginCubit, LoginState>(
                              builder: (context, state) {
                                final isLoading =
                                    state is LoginChange && state.isLoading;
                                return ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: buttonBgColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () => _submit(context),
                                  child: isLoading
                                      ? SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: buttonTextColor,
                                          ),
                                        )
                                      : Text(
                                          t['logIn']!,
                                          style: TextStyle(
                                            color: buttonTextColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                );
                              },
                            ),
                          ),
                          if (!kIsWeb) ...[
                            const SizedBox(height: 16),
                            Center(
                              child: IconButton(
                                iconSize: 44,
                                icon: Icon(
                                  Icons.fingerprint,
                                  color: isDark
                                      ? Colors.white
                                      : AppColors.primary,
                                ),
                                onPressed: () => _loginWithBiometrics(context),
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                t['dontHaveAccount']!,
                                style: TextStyle(color: subTextColor),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const SignupScreen(),
                                    ),
                                  );
                                },
                                child: Text(
                                  ' ${t['signUp']!}',
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
