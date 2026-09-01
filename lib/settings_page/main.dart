import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit.dart';
import 'state.dart';
import '../data/translations.dart';
import '../auth_gate.dart';
import '../app_colors.dart';
import '../home_page/Cubit/home_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {
  Map<String, String> _getTranslations(BuildContext context) {
    final langCode = context.read<LanguageCubit>().state.code;
    return appTranslations[langCode] ?? appTranslations['en']!;
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<ProfileCubit>().logout();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _contactSupport(BuildContext context) async {
    final success = await context.read<ProfileCubit>().contactSupport();
    if (!success && context.mounted) {
      final t = _getTranslations(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(t['emailError'] ?? 'Error sending email')),
      );
    }
  }

  Future<void> _showChangePassword(
    BuildContext context,
    Map<String, String> t,
  ) async {
    final changed = await showDialog<bool>(
      context: context,
      builder: (_) => _ChangePasswordDialog(
        translations: t,
        profileCubit: context.read<ProfileCubit>(),
        isDark: context.read<ThemeCubit>().state,
      ),
    );
    if (changed != true || !mounted) return;
    ScaffoldMessenger.of(this.context).showSnackBar(
      SnackBar(
        content: Text(t['passwordChanged'] ?? 'Password updated'),
      ),
    );
  }

  Future<void> _showDeleteAccount(
    BuildContext context,
    Map<String, String> t,
  ) async {
    final passwordController = TextEditingController();
    final isDark = context.read<ThemeCubit>().state;
    final titleColor = isDark ? Colors.white : Colors.black;
    final bodyColor = isDark ? Colors.white70 : Colors.black87;
    final fieldFill = isDark ? const Color(0xFF2C2C2C) : Colors.white;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        var deleting = false;
        var obscurePassword = true;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor:
                  isDark ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                t['deleteAccount'] ?? 'Delete account',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: titleColor,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t['deleteAccountWarning']!,
                    style: TextStyle(color: bodyColor, height: 1.4),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: obscurePassword,
                    enabled: !deleting,
                    style: TextStyle(color: titleColor),
                    decoration: InputDecoration(
                      labelText: t['currentPassword'] ?? 'Password',
                      labelStyle: TextStyle(color: bodyColor),
                      filled: true,
                      fillColor: fieldFill,
                      suffixIcon: IconButton(
                        onPressed: deleting
                            ? null
                            : () => setDialogState(
                                  () => obscurePassword = !obscurePassword,
                                ),
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: bodyColor,
                        ),
                      ),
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
                          color: isDark ? Colors.white : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed:
                      deleting ? null : () => Navigator.pop(dialogContext),
                  child: Text(
                    t['cancel'] ?? 'Cancel',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: titleColor,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: deleting
                      ? null
                      : () async {
                          setDialogState(() => deleting = true);
                          final error = await this
                              .context
                              .read<ProfileCubit>()
                              .deleteAccount(
                                password: passwordController.text,
                              );
                          if (!dialogContext.mounted) return;
                          if (error == null) {
                            if (!mounted) return;
                            this.context.read<HomeCubit>().onLoggedOut();
                            this.context.read<BudgetCubit>().onLoggedOut();
                            final navigator = Navigator.of(this.context);
                            Navigator.pop(dialogContext);
                            navigator.pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (_) => const AuthGate(),
                              ),
                              (route) => false,
                            );
                          } else {
                            setDialogState(() => deleting = false);
                            if (!mounted) return;
                            ScaffoldMessenger.of(this.context).showSnackBar(
                              SnackBar(
                                content: Text(t[error] ?? error),
                                backgroundColor: AppColors.expense,
                              ),
                            );
                          }
                        },
                  child: deleting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          t['delete'] ?? 'Delete',
                          style: const TextStyle(
                            color: AppColors.expense,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
    passwordController.dispose();
  }

  void _showCurrencyPicker(BuildContext context) {
    final cubit = context.read<CurrencyCubit>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('USD (\$)'),
                onTap: () {
                  cubit.changecurrency(const UsdCurrency());
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: const Text('EGP (ج.م)'),
                onTap: () {
                  cubit.changecurrency(const EgyCurrency());
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: const Text('EUR (€)'),
                onTap: () {
                  cubit.changecurrency(const EurCurrency());
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguagePicker(BuildContext context) {
    final cubit = context.read<LanguageCubit>();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: const Text('English'),
                onTap: () {
                  cubit.changelanguage(const EnglishLanguage());
                  Navigator.pop(dialogContext);
                },
              ),
              ListTile(
                title: const Text('العربية'),
                onTap: () {
                  cubit.changelanguage(const ArabicLanguage());
                  Navigator.pop(dialogContext);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showBudgetSheet(BuildContext context, Map<String, String> t) {
    final cubit = context.read<BudgetCubit>();
    final limitController = TextEditingController(
      text: cubit.state.budgetLimit == 0
          ? ''
          : cubit.state.budgetLimit.toString(),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BlocBuilder<BudgetCubit, BudgetState>(
                bloc: cubit,
                builder: (context, liveState) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Theme.of(
                        context,
                      ).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      liveState.budgetLimit > 0
                          ? '${t['spent'] ?? 'Spent'}: ${liveState.spent.toStringAsFixed(0)}  /  ${t['limit'] ?? 'Limit'}: ${liveState.budgetLimit.toStringAsFixed(0)}'
                          : (t['noBudgetSet'] ?? 'Not Set'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                },
              ),
              Text(
                t['setBudgetLimit'] ?? 'Set Budget Limit',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: limitController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  hintText: t['hintLimit'],
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  final value = double.tryParse(limitController.text);
                  if (value != null) {
                    cubit.setBudgetLimit(value);
                  }
                  Navigator.pop(dialogContext);
                },
                child: Text(t['saveLimit'] ?? 'Save Limit'),
              ),
              TextButton(
                onPressed: () {
                  cubit.resetSpent();
                  Navigator.pop(dialogContext);
                },
                child: Text(t['resetSpent'] ?? 'Reset Spent'),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showEditNameSheet(BuildContext context, Map<String, String> t) {
    final cubit = context.read<ProfileCubit>();
    final nameController = TextEditingController(text: cubit.state.name);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (dialogContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t['editProfile'] ?? t['editName']!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: t['yourName'] ?? 'Your Name',
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  // Expanded(
                  //   child: OutlinedButton.icon(
                  //     onPressed: () async {
                  //       await cubit.pickAndUpdateImage();
                  //     },
                  //     icon: const Icon(Icons.photo_camera_outlined),
                  //     label: Text(t['changePhoto'] ?? 'Photo'),
                  //   ),
                  // ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final text = nameController.text.trim();
                        if (text.isNotEmpty) {
                          cubit.updateName(text);
                        }
                        Navigator.pop(dialogContext);
                      },
                      child: Text(t['save'] ?? 'Save'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<ThemeCubit>().state;
    final backgroundColor = isDarkMode ? const Color(0xFF121212) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final cardBackgroundColor = isDarkMode
        ? const Color(0xFF1E1E1E)
        : Colors.white;
    final buttonBgColor = isDarkMode
        ? const Color(0xFF2C2C2C)
        : Colors.grey[200];

    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code] ?? appTranslations['en']!;
        final isArabic = langState.code == 'ar';

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: backgroundColor,
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      t['settings'] ?? 'Settings',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontFamily: 'Sora',
                      ),
                    ),
                    const SizedBox(height: 25),

                    // Vertical Profile Section
                    _buildCardContainer(
                      isDarkMode: isDarkMode,
                      cardBackgroundColor: cardBackgroundColor,
                      child: BlocBuilder<ProfileCubit, ProfileState>(
                        builder: (context, profileState) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Stack(
                                alignment: Alignment.bottomRight,
                                children: [
                                  GestureDetector(
                                    onTap: () => context
                                        .read<ProfileCubit>()
                                        .pickAndUpdateImage(),
                                    child: CircleAvatar(
                                      radius: 45,
                                      backgroundColor: Colors.cyan,
                                      backgroundImage: profileState.hasPhoto
                                          ? MemoryImage(profileState.imageBytes!)
                                          : null,
                                      child: profileState.hasPhoto
                                          ? null
                                          : const Icon(
                                              Icons.person,
                                              color: Colors.white,
                                              size: 40,
                                            ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => context
                                        .read<ProfileCubit>()
                                        .pickAndUpdateImage(),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: Colors.blue,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.camera_alt,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                profileState.name,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () => _showEditNameSheet(context, t),
                                icon: const Icon(Icons.edit, size: 16),
                                label: Text(t['editProfile'] ?? t['editName']!),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: textColor,
                                  side: BorderSide(
                                    color: isDarkMode
                                        ? Colors.white38
                                        : Colors.grey.shade400,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 25),
                    _buildSectionTitle(t['general'] ?? 'GENERAL', textColor),
                    const SizedBox(height: 15),

                    // General Section Card
                    _buildCardContainer(
                      isDarkMode: isDarkMode,
                      cardBackgroundColor: cardBackgroundColor,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _buildIconTile(Icons.translate, Colors.blue),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  t['language'] ?? 'Language',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              ElevatedButton(
                                onPressed: () => _showLanguagePicker(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: buttonBgColor,
                                  foregroundColor: textColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  langState.label,
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 20),
                          BlocBuilder<BudgetCubit, BudgetState>(
                            builder: (context, budgetState) {
                              Color statusColor = Colors.grey;
                              String statusLabel =
                                  t['noBudgetSet'] ?? 'No Budget';

                              if (budgetState is BudgetExceeded) {
                                statusColor = Colors.redAccent;
                                statusLabel = t['overBudget'] ?? 'Exceeded';
                              } else if (budgetState is BudgetWarning) {
                                statusColor = Colors.orangeAccent;
                                statusLabel = t['nearLimit'] ?? 'Warning';
                              } else if (budgetState.budgetLimit > 0) {
                                statusColor = Colors.green;
                                statusLabel = t['onTrack'] ?? 'On Track';
                              }

                              return InkWell(
                                onTap: () => _showBudgetSheet(context, t),
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4.0,
                                  ),
                                  child: Row(
                                    children: [
                                      _buildIconTile(
                                        Icons.notifications_none_rounded,
                                        statusColor,
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              t['budget'] ?? 'Budget',
                                              style: TextStyle(
                                                color: textColor,
                                                fontSize: 18,
                                              ),
                                            ),
                                            if (budgetState.budgetLimit > 0)
                                              Text(
                                                '${budgetState.spent.toStringAsFixed(0)} / ${budgetState.budgetLimit.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  color: Colors.grey,
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Chip(
                                        label: Text(
                                          statusLabel,
                                          style: TextStyle(
                                            color: statusColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        backgroundColor: statusColor.withValues(
                                          alpha: 0.15,
                                        ),
                                        side: BorderSide.none,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                          const Divider(height: 20),
                          Row(
                            children: [
                              _buildIconTile(Icons.attach_money, Colors.amber),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  t['currency'] ?? 'Currency',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 18,
                                  ),
                                ),
                              ),
                              BlocBuilder<CurrencyCubit, CurrencyState>(
                                builder: (context, state) {
                                  return ElevatedButton(
                                    onPressed: () =>
                                        _showCurrencyPicker(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: buttonBgColor,
                                      foregroundColor: textColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      '${state.symbol} (${state.code.toUpperCase()})',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                    _buildSectionTitle(
                      t['appearance'] ?? 'APPEARANCE',
                      textColor,
                    ),
                    const SizedBox(height: 15),

                    // Appearance Card
                    _buildCardContainer(
                      isDarkMode: isDarkMode,
                      cardBackgroundColor: cardBackgroundColor,
                      child: Row(
                        children: [
                          _buildIconTile(Icons.dark_mode_outlined, Colors.pink),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              t['darkMode'] ?? 'Dark Mode',
                              style: TextStyle(color: textColor, fontSize: 18),
                            ),
                          ),
                          Switch(
                            value: isDarkMode,
                            onChanged: (value) =>
                                context.read<ThemeCubit>().setDarkMode(value),
                            activeTrackColor: const Color(0xFF8C7DFF),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),
                    _buildSectionTitle(
                      t['dataManagement'] ?? 'SUPPORT & ACCOUNT',
                      textColor,
                    ),
                    const SizedBox(height: 15),

                    // Support Card
                    _buildCardContainer(
                      isDarkMode: isDarkMode,
                      cardBackgroundColor: cardBackgroundColor,
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () => _contactSupport(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                _buildIconTile(
                                  Icons.support_agent_rounded,
                                  Colors.blue,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t['contactSupport'] ??
                                            'Contact Support',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        t['contactSupportDesc'] ??
                                            'Get assistance with issues',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isArabic
                                      ? Icons.arrow_back_ios
                                      : Icons.arrow_forward_ios,
                                  color: Colors.grey,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 20),
                          InkWell(
                            onTap: () => _showChangePassword(context, t),
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                _buildIconTile(Icons.lock_outline, Colors.teal),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t['changePassword'] ??
                                            'Change password',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        t['changePasswordDesc'] ??
                                            'Update your password',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isArabic
                                      ? Icons.arrow_back_ios
                                      : Icons.arrow_forward_ios,
                                  color: Colors.grey,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 20),
                          InkWell(
                            onTap: () => _showDeleteAccount(context, t),
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                _buildIconTile(
                                  Icons.delete_forever_outlined,
                                  Colors.redAccent,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t['deleteAccount'] ?? 'Delete account',
                                        style: const TextStyle(
                                          color: Colors.redAccent,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        t['deleteAccountDesc'] ??
                                            'Remove your account and data',
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 20),
                          InkWell(
                            onTap: () => _logout(context),
                            borderRadius: BorderRadius.circular(12),
                            child: Row(
                              children: [
                                _buildIconTile(Icons.logout, Colors.redAccent),
                                const SizedBox(width: 16),
                                Text(
                                  t['logout'] ?? 'Log Out',
                                  style: const TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String text, Color color) {
    return Text(
      text,
      style: TextStyle(
        color: color,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildCardContainer({
    required bool isDarkMode,
    required Color cardBackgroundColor,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: isDarkMode ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: isDarkMode
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: child,
    );
  }

  Widget _buildIconTile(IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog({
    required this.translations,
    required this.profileCubit,
    required this.isDark,
  });

  final Map<String, String> translations;
  final ProfileCubit profileCubit;
  final bool isDark;

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  var _showCurrent = false;
  var _showNew = false;
  var _saving = false;
  String? _errorKey;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _errorKey = null;
    });
    String? error;
    try {
      error = await widget.profileCubit.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
    } catch (_) {
      error = 'authInternalError';
    }
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() {
      _saving = false;
      _errorKey = error;
    });
  }

  InputDecoration _decoration(String label, bool visible, VoidCallback toggle) {
    final isDark = widget.isDark;
    final bodyColor = isDark ? Colors.white70 : Colors.black87;
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: bodyColor),
      filled: true,
      fillColor: isDark ? const Color(0xFF2C2C2C) : Colors.white,
      suffixIcon: IconButton(
        onPressed: _saving ? null : toggle,
        icon: Icon(
          visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: bodyColor,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? Colors.transparent : Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? Colors.white : AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.translations;
    final isDark = widget.isDark;
    final titleColor = isDark ? Colors.white : Colors.black;
    final canSave = !_saving &&
        _currentController.text.isNotEmpty &&
        _newController.text.isNotEmpty;

    return AlertDialog(
      backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      title: Text(
        t['changePassword'] ?? 'Change password',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: titleColor,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _currentController,
              obscureText: !_showCurrent,
              enabled: !_saving,
              style: TextStyle(color: titleColor),
              onChanged: (_) => setState(() {}),
              decoration: _decoration(
                t['currentPassword'] ?? 'Current password',
                _showCurrent,
                () => setState(() => _showCurrent = !_showCurrent),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newController,
              obscureText: !_showNew,
              enabled: !_saving,
              style: TextStyle(color: titleColor),
              onChanged: (_) => setState(() {}),
              decoration: _decoration(
                t['newPassword'] ?? 'New password',
                _showNew,
                () => setState(() => _showNew = !_showNew),
              ),
            ),
            if (_errorKey != null) ...[
              const SizedBox(height: 12),
              Text(
                t[_errorKey!] ??
                    (t['authInternalError'] ??
                        'Something went wrong. Try again.'),
                style: const TextStyle(color: AppColors.expense),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: Text(
            t['cancel'] ?? 'Cancel',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: titleColor,
            ),
          ),
        ),
        TextButton(
          onPressed: canSave ? _save : null,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(
                  t['save'] ?? 'Save',
                  style: TextStyle(
                    color: isDark ? Colors.white : AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ],
    );
  }
}