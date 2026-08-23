import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'cubit/settings_cubit.dart';
import 'cubit/settings_state.dart';
import '../data/translations.dart';
import '../auth_gate.dart';
import '../local_storage.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends State<SettingsScreen> {

  Map<String, String> _t(BuildContext context) {
    return appTranslations[context.read<LanguageCubit>().state.code]!;
  }

  Future<void> _pickProfileImage(BuildContext context) async {
    final cubit = context.read<ProfileCubit>();
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      cubit.updateImage(picked.path);
    }
  }

  void _showEditNameSheet(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    final nameController = TextEditingController(text: cubit.state.name);
    final t = _t(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (dialogContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t['editName']!,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: t['yourName'],
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await _pickProfileImage(context);
                      },
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(t['changePhoto']!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameController.text.trim().isNotEmpty) {
                          cubit.updateName(nameController.text.trim());
                        }
                        Navigator.pop(dialogContext);
                      },
                      child: Text(t['save']!),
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

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    await LocalStorageService.clear();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const AuthGate()),
      (route) => false,
    );
  }

  Future<void> _contactSupport(BuildContext context) async {
    final uri = Uri(
      scheme: 'mailto',
      path: 'adam.egy6@gmail.com',
      query: 'subject=Support Request',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_t(context)['emailError']}: $e')),
        );
      }
    }
  }

  void _showBudgetSheet(BuildContext context) {
    final cubit = context.read<BudgetCubit>();
    final t = _t(context);
    final limitController =
        TextEditingController(text: cubit.state.budgetLimit == 0 ? '' : cubit.state.budgetLimit.toString());

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (dialogContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<BudgetCubit, BudgetState>(
                bloc: cubit,
                builder: (context, liveState) {
                  return Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${t['spent']}: ${liveState.spent.toStringAsFixed(0)}  /  ${t['limit']}: ${liveState.budgetLimit.toStringAsFixed(0)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  );
                },
              ),
              Text(
                t['setBudgetLimit']!,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: limitController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: t['hintLimit'],
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () {
                  final value = double.tryParse(limitController.text);
                  if (value != null) {
                    cubit.setBudgetLimit(value);
                  }
                },
                child: Text(t['saveLimit']!),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  cubit.resetSpent();
                },
                child: Text(t['resetSpent']!),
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
      builder: (dialogContext) {
        return Container(
          padding: const EdgeInsets.all(16),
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

  void _showCurrencyPicker(BuildContext context) {
    final cubit = context.read<CurrencyCubit>();
    showModalBottomSheet(
      context: context,
      builder: (dialogContext) {
        return Container(
          padding: const EdgeInsets.all(16),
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

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<ThemeCubit>().state;
    final backgroundColor = isDarkMode ? const Color(0xFF121212) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final cardBackgroundColor = isDarkMode
        ? const Color(0xFF2C2C2C)
        : const Color(0xFF1E1E1E);

    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t['settings']!,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        fontFamily: 'Sora',
                      ),
                    ),
                    const SizedBox(height: 25),

                    Container(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: BlocBuilder<ProfileCubit, ProfileState>(
                        builder: (context, profileState) {
                          return Row(
                            children: [
                              GestureDetector(
                                onTap: () => _pickProfileImage(context),
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundColor: Colors.cyan,
                                  backgroundImage: profileState.imagePath != null
                                      ? FileImage(File(profileState.imagePath!))
                                      : null,
                                  child: profileState.imagePath == null
                                      ? const Icon(Icons.person, color: Colors.white)
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      profileState.name,
                                      style: const TextStyle(color: Colors.white, fontSize: 18),
                                    ),
                                    
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _showEditNameSheet(context),
                                icon: const Icon(Icons.edit, color: Colors.white),
                              ),
                            ],
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 25),

                    Padding(
                      padding: EdgeInsets.zero,
                      child: Text(
                        t['general']!,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    Container(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.translate,
                                  color: Colors.blue,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  t['language']!,
                                  style: const TextStyle(color: Colors.white, fontSize: 18),
                                ),
                              ),
                              Builder(
                                builder: (innerContext) {
                                  return ElevatedButton(
                                    onPressed: () =>
                                        _showLanguagePicker(innerContext),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey[800],
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      langState.label,
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 18),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Colors.grey, thickness: 1),
                          const SizedBox(height: 10),

                          BlocBuilder<BudgetCubit, BudgetState>(
                            builder: (context, budgetState) {
                              Color statusColor;
                              String statusLabel;
                              if (budgetState is BudgetExceeded) {
                                statusColor = Colors.redAccent;
                                statusLabel = t['overBudget']!;
                              } else if (budgetState is BudgetWarning) {
                                statusColor = Colors.orangeAccent;
                                statusLabel = t['nearLimit']!;
                              } else if (budgetState.budgetLimit > 0) {
                                statusColor = Colors.greenAccent.shade400;
                                statusLabel = t['onTrack']!;
                              } else {
                                statusColor = Colors.grey;
                                statusLabel = t['noBudgetSet']!;
                              }

                              return Builder(
                                builder: (innerContext) {
                                  return InkWell(
                                    onTap: () => _showBudgetSheet(innerContext),
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(
                                            Icons.notifications_none_rounded,
                                            color: statusColor,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                t['budget']!,
                                                style: const TextStyle(
                                                    color: Colors.white, fontSize: 18),
                                              ),
                                              if (budgetState.budgetLimit > 0)
                                                Text(
                                                  '${budgetState.spent.toStringAsFixed(0)} / ${budgetState.budgetLimit.toStringAsFixed(0)}',
                                                  style: const TextStyle(
                                                      color: Colors.grey, fontSize: 12),
                                                ),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 8,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            statusLabel,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Colors.grey, thickness: 1),
                          const SizedBox(height: 10),

                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.amber.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.attach_money,
                                  color: Colors.amber,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Text(
                                  t['currency']!,
                                  style: const TextStyle(color: Colors.white, fontSize: 18),
                                ),
                              ),
                              BlocBuilder<CurrencyCubit, CurrencyState>(
                                builder: (context, state) {
                                  return ElevatedButton(
                                    onPressed: () => _showCurrencyPicker(context),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.grey[800],
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    child: Text(
                                      '${state.symbol} (${state.code.toUpperCase()})',
                                      style: const TextStyle(
                                        color: Colors.white,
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

                    Padding(
                      padding: EdgeInsets.zero,
                      child: Text(
                        t['appearance']!,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    Container(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.pink.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.dark_mode_outlined,
                              color: Colors.pink,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              t['darkMode']!,
                              style: const TextStyle(color: Colors.white, fontSize: 18),
                            ),
                          ),
                          Switch(
                            value: isDarkMode,
                            onChanged: (value) {
                              context.read<ThemeCubit>().setDarkMode(value);
                            },
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF8C7DFF),
                            inactiveThumbColor: Colors.grey,
                            inactiveTrackColor: Colors.black26,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    Padding(
                      padding: EdgeInsets.zero,
                      child: Text(
                        t['dataManagement']!,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),

                    Container(
                      margin: EdgeInsets.zero,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: cardBackgroundColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Builder(
                            builder: (innerContext) {
                              return InkWell(
                                onTap: () => _contactSupport(innerContext),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.blue.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.support_agent_rounded,
                                        color: Colors.blue,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t['contactSupport']!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            t['contactSupportDesc']!,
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
                              );
                            },
                          ),
                          const SizedBox(height: 10),
                          const Divider(color: Colors.grey, thickness: 1),
                          const SizedBox(height: 10),
                          Builder(
                            builder: (innerContext) {
                              return InkWell(
                                onTap: () => _logout(innerContext),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.redAccent.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.logout_rounded,
                                        color: Colors.redAccent,
                                        size: 22,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            t['logout']!,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            t['logoutDesc']!,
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
                              );
                            },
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
}