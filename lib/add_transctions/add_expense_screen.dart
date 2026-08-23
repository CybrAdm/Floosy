import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/home_page/cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/settings_page/cubit/settings_state.dart';
import 'package:flosy/data/transaction_model.dart';
import 'cubit/add_expense_cubit.dart';
import 'cubit/add_expense_state.dart';

class AddExpenseScreen extends StatelessWidget {
  const AddExpenseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AddExpenseCubit(
        homeCubit: context.read<HomeCubit>(),
        budgetCubit: context.read<BudgetCubit>(),
      ),
      child: const _AddExpenseView(),
    );
  }
}

class _AddExpenseView extends StatelessWidget {
  const _AddExpenseView();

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
                : const ColorScheme.light(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && context.mounted) {
      context.read<AddExpenseCubit>().dateChanged(picked);
    }
  }

  String _formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LanguageCubit, LanguageState>(
      builder: (context, langState) {
        final t = appTranslations[langState.code]!;
        final isArabic = langState.code == 'ar';
        final isDark = context.watch<ThemeCubit>().state;
        final backgroundColor =
            isDark ? AppColors.backgroundDark : AppColors.background;
        final textColor = isDark ? Colors.white : Colors.black;
        final cardBackgroundColor =
            isDark ? const Color(0xFF2C2C2C) : const Color(0xFF1E1E1E);

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            backgroundColor: backgroundColor,
            body: SafeArea(
              child: BlocListener<AddExpenseCubit, AddExpenseState>(
                listenWhen: (previous, current) =>
                    previous.status != current.status,
                listener: (context, state) {
                  if (state.status == AddExpenseStatus.success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(t['transactionSaved']!),
                        backgroundColor:
                            isDark ? const Color(0xFF2C2C2C) : AppColors.primary,
                      ),
                    );
                    Navigator.of(context).maybePop();
                  } else if (state.status == AddExpenseStatus.failure &&
                      state.errorMessage != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(t[state.errorMessage!] ?? state.errorMessage!),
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
                              cardBackgroundColor: cardBackgroundColor,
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
                              cardBackgroundColor: cardBackgroundColor,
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
                              onTap: (date) =>
                                  _pickDate(context, date, isDark),
                              formatDate: _formatDate,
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
              t['addTransaction']!,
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
  final Color cardBackgroundColor;

  const _AmountCard({
    required this.t,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final symbol = context.watch<CurrencyCubit>().state.symbol;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t['amount']!,
            style: const TextStyle(fontSize: 15, color: Colors.white70),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF121212),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Text(
                  symbol,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                    decoration: const InputDecoration(
                      hintText: '0.00',
                      hintStyle: TextStyle(color: Colors.white38),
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
  final Color cardBackgroundColor;

  const _TitleField({
    required this.t,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: cardBackgroundColor,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: BlocBuilder<AddExpenseCubit, AddExpenseState>(
        buildWhen: (previous, current) => previous.type != current.type,
        builder: (context, state) {
          return TextField(
            style: const TextStyle(fontSize: 16, color: Colors.white),
            decoration: InputDecoration(
              hintText: state.type == TransactionType.income
                  ? t['hintTitleIncome']
                  : t['hintTitle'],
              hintStyle: const TextStyle(color: Colors.white38),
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
  final Color cardBackgroundColor;

  const _DateField({
    required this.onTap,
    required this.formatDate,
    required this.cardBackgroundColor,
  });

  @override
  Widget build(BuildContext context) {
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
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121212),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  formatDate(state.date),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.chevron_right, color: Colors.white38),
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
          ),
          child: Row(
            children: [
              _typeButton(
                context: context,
                label: t['expense']!,
                selected: state.type == TransactionType.expense,
                isDark: isDark,
                onTap: () => context
                    .read<AddExpenseCubit>()
                    .typeChanged(TransactionType.expense),
              ),
              _typeButton(
                context: context,
                label: t['income']!,
                selected: state.type == TransactionType.income,
                isDark: isDark,
                onTap: () => context
                    .read<AddExpenseCubit>()
                    .typeChanged(TransactionType.income),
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
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? Colors.white
                : (isDark ? const Color(0xFF1E1E1E) : const Color(0xFF2C2C2C)),
            borderRadius: BorderRadius.circular(10),
            border: selected ? Border.all(color: const Color(0xffdddddd)) : null,
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: selected ? Colors.black : Colors.white,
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
            return InkWell(
              onTap: () =>
                  context.read<AddExpenseCubit>().categorySelected(index),
              borderRadius: BorderRadius.circular(18),
              child: Container(
                padding: isSelected && !isDark
                    ? const EdgeInsets.all(2)
                    : EdgeInsets.zero,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: isSelected && !isDark
                      ? Border.all(color: Colors.black, width: 2)
                      : null,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white12 : Colors.black26),
                      width: isSelected ? 2 : 1,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    color: cardBackgroundColor,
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
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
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
