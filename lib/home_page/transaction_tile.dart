import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/add_transctions/expense_category.dart';
import 'package:flosy/settings_page/cubit.dart';
import 'package:flosy/transaction_actions.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel tx;
  final String symbol;

  const TransactionCard({
    super.key,
    required this.tx,
    required this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.watch<ThemeCubit>().state;
    final t = appTranslations[context.watch<LanguageCubit>().state.code]!;

    final cardBackgroundColor =
        isDarkMode ? const Color(0xFF2C2C2C) : Colors.white;
    final textColor = isDarkMode ? Colors.white : Colors.black;
    final secondaryTextColor = isDarkMode ? Colors.grey : Colors.grey.shade600;

    final isIncome = tx.type == TransactionType.income;
    final date = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
    final categoryLabel =
        t[translationKeyForCategory(tx.category, tx.type)] ?? tx.category;

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        await confirmDeleteTransaction(context, tx);
        return false;
      },
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: AppColors.expense,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: InkWell(
        onTap: () => openTransactionEditor(context, existing: tx),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: cardBackgroundColor,
            border: isDarkMode ? null : Border.all(color: Colors.grey.shade300),
            boxShadow: [
              BoxShadow(
                color: isDarkMode
                    ? Colors.black.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: isDarkMode ? 4 : 8,
                offset: const Offset(0, 2),
              ),
            ],
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 55,
                height: 55,
                decoration: BoxDecoration(
                  color: (isIncome ? AppColors.income : AppColors.expense)
                      .withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  tx.icon,
                  color: isIncome ? AppColors.income : AppColors.expense,
                  size: 28,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tx.title,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      categoryLabel,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      style: TextStyle(
                        color: secondaryTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${isIncome ? '+' : '-'}${tx.amount.toStringAsFixed(0)} $symbol',
                style: TextStyle(
                  color: isIncome ? AppColors.income : AppColors.expense,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert,
                  color: secondaryTextColor,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    openTransactionEditor(context, existing: tx);
                  } else if (value == 'delete') {
                    confirmDeleteTransaction(context, tx);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text(t['editTransaction'] ?? t['editName']!),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      t['delete'] ?? 'Delete',
                      style: const TextStyle(color: AppColors.expense),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
