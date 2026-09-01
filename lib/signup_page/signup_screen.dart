import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/signup_page/cubit/signup_state.dart';
import 'package:flosy/signup_page/cubit/signup_cubit.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/app_colors.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    final cubit = context.read<SignupCubit>();

    final success = await cubit.signUpWithFirebase(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
    );

    if (!context.mounted) return;

    if (success) {
      await context.read<ProfileCubit>().updateName(nameController.text.trim());
      if (!context.mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      return;
    }

    if (cubit.emptyFeilds || cubit.invalidEmail) return;

    final t = appTranslations[context.read<LanguageCubit>().state.code]!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t[cubit.errorMessage] ?? t['authInternalError']!),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SignupCubit(),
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
                        children: <Widget>[
                          IconButton(
                            onPressed: () {
                              if (Navigator.of(context).canPop()) {
                                Navigator.of(context).pop();
                              }
                            },
                            icon: Icon(
                              Icons.arrow_back,
                              size: 32,
                              color: textColor,
                            ),
                          ),
                          Text(
                            t['createAccount']!,
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Sora',
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            t['appTagline']!,
                            style: TextStyle(color: subTextColor),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            '${t['fullName']!}*',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: nameController,
                            style: TextStyle(
                              color: textColor,
                              fontFamily: 'Sora',
                            ),
                            onChanged: (value) {
                              context.read<SignupCubit>().liveValidate(
                                name: value,
                                email: emailController.text,
                                password: passwordController.text,
                              );
                            },
                            decoration: InputDecoration(
                              hintText: t['enterYourName']!,
                              hintStyle: TextStyle(color: subTextColor),
                              prefixIcon: Icon(
                                Icons.person_outline,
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
                          const SizedBox(height: 18),
                          Text(
                            '${t['emailAddress']!}*',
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
                              context.read<SignupCubit>().liveValidate(
                                name: nameController.text,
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
                          BlocBuilder<SignupCubit, SignupState>(
                            builder: (context, state) {
                              if (state is SignupChange && state.invalidEmail) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 5),
                                      Text(
                                        t['invalidGmail']!,
                                        style: const TextStyle(
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                          const SizedBox(height: 18),
                          Text(
                            '${t['password']!}*',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 8),
                          BlocBuilder<SignupCubit, SignupState>(
                            builder: (context, state) {
                              final obscurePassword = state is SignupChange
                                  ? state.obscurePassword
                                  : context.read<SignupCubit>().obscurePassword;
                              return TextField(
                                controller: passwordController,
                                obscureText: obscurePassword,
                                style: TextStyle(
                                  color: textColor,
                                  fontFamily: 'Sora',
                                ),
                                onChanged: (value) {
                                  context.read<SignupCubit>().liveValidate(
                                    name: nameController.text,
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
                                          .read<SignupCubit>()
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
                          const SizedBox(height: 12),
                          BlocBuilder<SignupCubit, SignupState>(
                            builder: (context, state) {
                              if (state is SignupChange && state.emptyFeilds) {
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
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: BlocBuilder<SignupCubit, SignupState>(
                              builder: (context, state) {
                                final isLoading =
                                    state is SignupChange && state.isLoading;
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
                                          t['signUp']!,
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
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                t['haveAccount']!,
                                style: TextStyle(color: subTextColor),
                              ),
                              GestureDetector(
                                onTap: () {
                                  if (Navigator.of(context).canPop()) {
                                    Navigator.of(context).pop();
                                  }
                                },
                                child: Text(
                                  ' ${t['logIn']!}',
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
