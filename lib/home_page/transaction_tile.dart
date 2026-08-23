import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';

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
        isDarkMode ? const Color(0xFF2C2C2C) : const Color(0xFF1E1E1E);
    const textColor = Colors.white;

    final isIncome = tx.type == TransactionType.income;
    final date = '${tx.date.day}/${tx.date.month}/${tx.date.year}';
    final categoryLabel = t['cat${tx.category}'] ?? tx.category;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        boxShadow: [
              BoxShadow(
            color: Colors.black,
            blurRadius: 4,
            offset:  Offset(0, 2),
          ),
            ],
            color: isDarkMode ? cardBackgroundColor : null,
            gradient: isDarkMode ? null : AppColors.primaryGradient,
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
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  categoryLabel,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    color: Colors.grey,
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
        ],
      ),
    );
  }
}
