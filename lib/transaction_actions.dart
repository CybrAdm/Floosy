import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flosy/add_transctions/add_expense_screen.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/data/translations.dart';
import 'package:flosy/data/transaction_model.dart';
import 'package:flosy/home_page/Cubit/home_cubit.dart';
import 'package:flosy/settings_page/cubit.dart';

Future<void> openTransactionEditor(
  BuildContext context, {
  TransactionModel? existing,
}) async {
  final created = await Navigator.of(context).push<TransactionModel?>(
    MaterialPageRoute(
      builder: (_) => AddExpenseScreen(existing: existing),
    ),
  );
  if (!context.mounted || created == null || existing != null) return;
  _showUndoSnackBar(
    context,
    messageKey: 'transactionSaved',
    onUndo: () {
      context.read<HomeCubit>().deleteTransaction(created.id);
      context.read<BudgetCubit>().applyTransactionChange(
            before: created,
            after: null,
          );
    },
  );
}

Future<void> confirmDeleteTransaction(
  BuildContext context,
  TransactionModel tx,
) async {
  final t = appTranslations[context.read<LanguageCubit>().state.code]!;
  final isDark = context.read<ThemeCubit>().state;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        title: Text(t['deleteTransaction']!),
        content: Text(t['deleteTransactionConfirm']!),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(t['cancel']!),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              t['delete']!,
              style: const TextStyle(color: AppColors.expense),
            ),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) return;
  await context.read<HomeCubit>().deleteTransaction(tx.id);
  if (!context.mounted) return;
  context.read<BudgetCubit>().applyTransactionChange(before: tx, after: null);
  _showUndoSnackBar(
    context,
    messageKey: 'transactionDeleted',
    onUndo: () {
      context.read<HomeCubit>().addTransaction(tx);
      context.read<BudgetCubit>().applyTransactionChange(
            before: null,
            after: tx,
          );
    },
  );
}

void _showUndoSnackBar(
  BuildContext context, {
  required String messageKey,
  required VoidCallback onUndo,
}) {
  final t = appTranslations[context.read<LanguageCubit>().state.code]!;
  final isDark = context.read<ThemeCubit>().state;
  ScaffoldMessenger.of(context).clearSnackBars();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(t[messageKey]!),
      backgroundColor: isDark ? const Color(0xFF2C2C2C) : AppColors.primary,
      action: SnackBarAction(
        label: t['undo']!,
        textColor: isDark ? Colors.white : Colors.white,
        onPressed: onUndo,
      ),
    ),
  );
}
