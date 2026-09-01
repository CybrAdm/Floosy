import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/add_transctions/cubit/add_expense_cubit.dart';
import 'package:flosy/add_transctions/cubit/add_expense_state.dart';
import 'package:flosy/budget_alert.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key, this.existing});

  final TransactionModel? existing;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddExpenseCubit(
        homeCubit: context.read<HomeCubit>(),
        budgetCubit: context.read<BudgetCubit>(),
        existing: existing,
      ),
      child: const _AddExpenseView(),
    );
  }
}

class _AddExpenseView extends StatefulWidget {
  const _AddExpenseView();

  @override
  State<_AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<_AddExpenseView> {
  late final TextEditingController _amountController;
  late final TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    final state = context.read<AddExpenseCubit>().state;
    _amountController = TextEditingController(
      text: state.amount > 0 ? state.amount.toStringAsFixed(0) : '',
    );
    _titleController = TextEditingController(text: state.title);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(
    BuildContext context,
    DateTime current,
    bool isDark,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? const ColorScheme.dark(
                    primary: Colors.white,
                    onPrimary: Colors.black,
                    surface: Color(0xFF1E1E1E),
                    onSurface: Colors.white,
                  )
                : const ColorScheme.light(
                    primary: AppColors.primary,
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && context.mounted) {
      context.read<AddExpenseCubit>().dateChanged(picked);
    }
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isArabic = langState.code == 'ar';
        final isDark = context.watch<ThemeCubit>().state;

        final backgroundColor = isDark
            ? AppColors.backgroundDark
            : Colors.white;
        final textColor = isDark ? Colors.white : Colors.black;
        final cardBackgroundColor = isDark
            ? const Color(0xFF2C2C2C)
            : Colors.white;

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: backgroundColor,
            body: SafeArea(
              child: BlocListener<AddExpenseCubit, AddExpenseState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status,
                listener: (context, state) async {
                  if (state.status == AddExpenseStatus.success) {
                    if (state.type == TransactionType.expense) {
                      await showBudgetAlert(
                        context,
                        context.read<BudgetCubit>().state,
                      );
                    }
                    if (context.mounted) {
                      Navigator.of(
                        context,
                      ).pop(state.isEditing ? null : state.savedTransaction);
                    }
                  } else if (state.status == AddExpenseStatus.failure &&
                      state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          t[state.errorMessage!] ?? state.errorMessage!,
                        ),
                        backgroundColor: AppColors.expense,
                      ),
                    );
                  }
                },
                child: Column(
                  children: [
                    _buildHeader(context, t, isDark, textColor),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            _TypeSelector(
                              t: t,
                              isDark: isDark,
                              cardBackgroundColor: cardBackgroundColor,
                            ),
                            const SizedBox(height: 24),
                            _AmountCard(
                              t: t,
                              isDark: isDark,
                              cardBackgroundColor: cardBackgroundColor,
                              controller: _amountController,
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(
                              Icons.text_fields,
                              t['title']!,
                              isDark,
                              textColor,
                            ),
                            const SizedBox(height: 8),
                            _TitleField(
                              t: t,
                              isDark: isDark,
                              cardBackgroundColor: cardBackgroundColor,
                              controller: _titleController,
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(
                              Icons.calendar_today,
                              t['date']!,
                              isDark,
                              textColor,
                            ),
                            const SizedBox(height: 8),
                            _DateField(
                              onTap: (date) => _pickDate(context, date, isDark),
                              formatDate: _formatDate,
                              isDark: isDark,
                              cardBackgroundColor: cardBackgroundColor,
                            ),
                            const SizedBox(height: 24),
                            _sectionLabel(
                              Icons.apps,
                              t['category']!,
                              isDark,
                              textColor,
                            ),
                            const SizedBox(height: 8),
                            _CategoryGrid(
                              t: t,
                              isDark: isDark,
                              cardBackgroundColor: cardBackgroundColor,
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                    _SaveButton(t: t, isDark: isDark),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    Map<String, String> t,
    bool isDark,
    Color textColor,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _circleIconButton(
            icon: Icons.close,
            isDark: isDark,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Text(
              context.watch<AddExpenseCubit>().state.isEditing
                  ? (t['editTransaction'] ?? t['addTransaction']!)
                  : t['addTransaction']!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: textColor,
                fontFamily: 'Sora',
              ),
            ),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDark ? Colors.white : Colors.black,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: isDark ? Colors.black : Colors.white,
          size: 22,
        ),
      ),
    );
  }

  Widget _sectionLabel(
    IconData icon,
    String text,
    bool isDark,
    Color textColor,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2C2C2C) : const Color(0xFFF0F0F0),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(icon, size: 16, color: textColor),
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      ],
    );
  }
}

class _AmountCard extends StatelessWidget {
  final Map<String, String> t;
  final bool isDark;
  final Color cardBackgroundColor;
  final TextEditingController controller;

  const _AmountCard({
    required this.t,
    required this.isDark,
    required this.cardBackgroundColor,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = context.watch<CurrencyCubit>().state.symbol;
    final inputBgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF8F9FA);
    final inputTextColor = isDark ? Colors.white : Colors.black;
    final hintColor = isDark ? Colors.white38 : Colors.grey.shade400;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t['amount']!,
            style: TextStyle(
              fontSize: 15,
              color: isDark ? Colors.white70 : Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: inputBgColor,
              borderRadius: BorderRadius.circular(14),
              border: isDark ? null : Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                Text(
                  symbol,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: inputTextColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: inputTextColor,
                    ),
                    decoration: InputDecoration(
                      hintText: '0.00',
                      hintStyle: TextStyle(color: hintColor),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                    onChanged: (value) =>
                        context.read<AddExpenseCubit>().amountChanged(value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleField extends StatelessWidget {
  final Map<String, String> t;
  final bool isDark;
  final Color cardBackgroundColor;
  final TextEditingController controller;

  const _TitleField({
    required this.t,
    required this.isDark,
    required this.cardBackgroundColor,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: isDark ? null : Border.all(color: Colors.grey.shade300),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<AddExpenseCubit, AddExpenseState>(
        buildWhen: (previous, current) => previous.type != current.type,
        builder: (context, state) {
          return TextField(
            controller: controller,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white : Colors.black,
            ),
            decoration: InputDecoration(
              hintText: state.type == TransactionType.income
                  ? t['hintTitleIncome']
                  : t['hintTitle'],
              hintStyle: TextStyle(
                color: isDark ? Colors.white38 : Colors.grey.shade400,
              ),
              border: InputBorder.none,
            ),
            onChanged: (value) =>
                context.read<AddExpenseCubit>().titleChanged(value),
          );
        },
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final void Function(DateTime current) onTap;
  final String Function(DateTime) formatDate;
  final bool isDark;
  final Color cardBackgroundColor;

  const _DateField({
    required this.onTap,
    required this.formatDate,
    required this.isDark,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final iconBgColor = isDark
        ? const Color(0xFF121212)
        : const Color(0xFFF0F0F0);

    return BlocBuilder<AddExpenseCubit, AddExpenseState>(
      buildWhen: (previous, current) => previous.date != current.date,
      builder: (context, state) {
        return InkWell(
          onTap: () => onTap(state.date),
          borderRadius: BorderRadius.circular(14),
          child: Container(
            decoration: BoxDecoration(
              color: cardBackgroundColor,
              borderRadius: BorderRadius.circular(14),
              border: isDark ? null : Border.all(color: Colors.grey.shade300),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: iconBgColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatDate(state.date),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.chevron_right,
                  color: isDark ? Colors.white38 : Colors.grey.shade400,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TypeSelector extends StatelessWidget {
  final Map<String, String> t;
  final bool isDark;
  final Color cardBackgroundColor;

  const _TypeSelector({
    required this.t,
    required this.isDark,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExpenseCubit, AddExpenseState>(
      buildWhen: (previous, current) => previous.type != current.type,
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cardBackgroundColor,
            borderRadius: BorderRadius.circular(18),
            border: isDark ? null : Border.all(color: Colors.grey.shade300),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Row(
            children: [
              _typeButton(
                context: context,
                label: t['expense']!,
                selected: state.type == TransactionType.expense,
                isDark: isDark,
                onTap: () => context.read<AddExpenseCubit>().typeChanged(
                  TransactionType.expense,
                ),
              ),
              _typeButton(
                context: context,
                label: t['income']!,
                selected: state.type == TransactionType.income,
                isDark: isDark,
                onTap: () => context.read<AddExpenseCubit>().typeChanged(
                  TransactionType.income,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _typeButton({
    required BuildContext context,
    required String label,
    required bool selected,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    final Color buttonBgColor;
    final Color buttonTextColor;

    if (isDark) {
      buttonBgColor = selected ? Colors.white : const Color(0xFF1E1E1E);
      buttonTextColor = selected ? Colors.black : Colors.white;
    } else {
      buttonBgColor = selected ? Colors.black : Colors.grey.shade100;
      buttonTextColor = selected ? Colors.white : Colors.black;
    }

    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: buttonBgColor,
            borderRadius: BorderRadius.circular(10),
            border: selected && isDark
                ? Border.all(color: const Color(0xffdddddd))
                : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: buttonTextColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  final Map<String, String> t;
  final bool isDark;
  final Color cardBackgroundColor;

  const _CategoryGrid({
    required this.t,
    required this.isDark,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExpenseCubit, AddExpenseState>(
      buildWhen: (previous, current) =>
          previous.selectedCategoryIndex != current.selectedCategoryIndex ||
          previous.type != current.type,
      builder: (context, state) {
        final categories = state.categories;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.0,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = state.selectedCategoryIndex == index;

            final borderColor = isSelected
                ? (isDark ? Colors.white : Colors.black)
                : (isDark ? Colors.white12 : Colors.grey.shade300);

            final categoryTextColor = isDark ? Colors.white : Colors.black;

            return InkWell(
              onTap: () =>
                  context.read<AddExpenseCubit>().categorySelected(index),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: borderColor,
                    width: isSelected ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  color: cardBackgroundColor,
                  boxShadow: !isDark && !isSelected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: category.color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          category.emoji,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t[category.translationKey] ?? category.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: categoryTextColor,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SaveButton extends StatelessWidget {
  final Map<String, String> t;
  final bool isDark;

  const _SaveButton({required this.t, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddExpenseCubit, AddExpenseState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        final isSubmitting = state.status == AddExpenseStatus.submitting;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () => context.read<AddExpenseCubit>().submit(),
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Colors.white : AppColors.primary,
                foregroundColor: isDark ? Colors.black : Colors.white,
                disabledBackgroundColor: isDark
                    ? Colors.white.withValues(alpha: 0.6)
                    : AppColors.primary.withValues(alpha: 0.6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: isSubmitting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: isDark ? Colors.black : Colors.white,
                      ),
                    )
                  : Text(
                      t['save']!,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
