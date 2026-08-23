import 'package:flosy/signup_page/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:flosy/login_page/cubit/login_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/login_page/cubit/login_cubit.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';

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
        content: Text(
          t[cubit.errorMessage] ?? t['authInternalError']!,
        ),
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
        content: Text(
          t[cubit.errorMessage] ?? t['resetEmailError']!,
        ),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginCubit(),
      child: Builder(builder: (context) {
        return BlocBuilder<LanguageCubit, LanguageState>(
          builder: (context, langState) {
            final t = appTranslations[langState.code]!;
            final isDark = context.watch<ThemeCubit>().state;
            final linkColor = isDark ? Colors.white : Colors.black;
            return Scaffold(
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
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Sora',
                          ),
                        ),
                        const SizedBox(height: 32),
                        Text(
                          t['emailAddress']!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) {
                            context.read<LoginCubit>().liveValidate(
                                  email: value,
                                  password: passwordController.text,
                                );
                          },
                          decoration: InputDecoration(
                            hintText: t['enterYourEmail']!,
                            prefixIcon: const Icon(Icons.email_outlined),
                            filled: true,
                            fillColor: const Color.fromARGB(39, 158, 158, 158),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        BlocBuilder<LoginCubit, LoginState>(
                          builder: (context, state) {
                            if (state is LoginChange && state.invalidEmail) {
                              return Row(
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
                              );
                            }
                            return const SizedBox();
                          },
                        ),
                        const SizedBox(height: 15),
                        Text(
                          t['password']!,
                          style: const TextStyle(fontWeight: FontWeight.w600),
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
                              onChanged: (value) {
                                context.read<LoginCubit>().liveValidate(
                                      email: emailController.text,
                                      password: value,
                                    );
                              },
                              decoration: InputDecoration(
                                hintText: t['enterYourPassword']!,
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () {
                                    context
                                        .read<LoginCubit>()
                                        .changeVisibility();
                                  },
                                ),
                                filled: true,
                                fillColor:
                                    const Color.fromARGB(39, 158, 158, 158),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            );
                          },
                        ),
                        SizedBox(height: 8),
                        Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: BlocBuilder<LoginCubit, LoginState>(
                            builder: (context, state) {
                              final isLoading = state is LoginChange &&
                                  state.isLoading;
                              return TextButton(
                                onPressed: isLoading
                                    ? null
                                    : () => _forgotPassword(context, t),
                                  
                                child: Text(
                                  t['forgotPassword']!,
                                  style: TextStyle(
                                    color: linkColor,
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
                              final isLoading = state is LoginChange &&
                                  state.isLoading;
                              return ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                onPressed: isLoading
                                    ? null
                                    : () => _submit(context),
                                child: isLoading
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.5,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        t['logIn']!,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        ),
                                      ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(t['dontHaveAccount']!),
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
                                  color: linkColor,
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
      }),
    );
  }
}
