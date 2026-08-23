import 'package:flosy/home_page/cubit/home_state.dart';
import 'package:flutter/material.dart';
import 'package:flosy/app_colors.dart';
import 'package:flosy/home_page/transaction_tile.dart';
import 'package:flosy/settings_page/cubit/settings_cubit.dart';
import 'package:flosy/data/translations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeContent extends StatelessWidget {
  final HomeLoaded state;
  final bool isDark;
  final Color textColor;
  final Color secondaryText;
  const HomeContent({
    super.key,
    required this.state,
    required this.isDark,
    required this.textColor,
    required this.secondaryText,
  });

  String _firstTwoNames(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return fullName;
    if (parts.length == 1) return parts.first;
    return '${parts[0]} ${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    final fullName = context.select((ProfileCubit cubit) => cubit.state.name);
    final welcomeName = _firstTwoNames(fullName);
    final symbol =
        context.select((CurrencyCubit cubit) => cubit.state.symbol);
    final t = appTranslations[
        context.select((LanguageCubit cubit) => cubit.state.code)]!;
    return ListView(
      physics: BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
        children: [
         Row(
          children: [
            Icon(
              Icons.waving_hand,
              size: 32,
              color: isDark ? Colors.white : Colors.black,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '${t['welcome']}, $welcomeName',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                  fontFamily: 'Sora',
                ),
              ),
            ),
          ],
        ),

         SizedBox(height: 25),
 
        Container(
          padding:  EdgeInsets.all(20),
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
            color: Colors.black,
            blurRadius: 4,
            offset:  Offset(0, 2),
          ),
            ],
            gradient: AppColors.primaryGradient,
            
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(
                t['currentbalance']!,
                style: TextStyle(fontSize: 20, color: AppColors.textPrimaryDark),
              ),

               SizedBox(height: 4),

              Text(
                '${state.balance.toStringAsFixed(0)} $symbol',
                style:  TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryDark,
                ),
              ),

              SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: 0.5),
                  ),
                ),
                padding: EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['income']!,
                          style: TextStyle(fontSize: 10, color: AppColors.textPrimaryDark),
                        ),

                        SizedBox(height: 2),

                        Text(
                          '+${state.totalIncome.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.income,
                          ),
                        ),
                      ],
                    ),
 
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          t['expense']!,
                          style: TextStyle(fontSize: 10, color: AppColors.textPrimaryDark),
                        ),

                         SizedBox(height: 2),

                        Text(
                          '-${state.totalExpense.toStringAsFixed(0)}',
                          style:  TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.expense,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
 
         SizedBox(height: 20),
 
         Text(
          t['lasttransactions']!,
          style: TextStyle(
              fontSize: 15, fontWeight: FontWeight.bold, color: textColor),
        ),

         SizedBox(height: 10),
 
        if (state.transactions.isEmpty)
           Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Text(t['noTransactions']!,
                  style: TextStyle(color: secondaryText)),
            ),
          )
        else
          ...state.transactions.take(5).map(
            (tx) => TransactionCard(
              tx: tx,
              symbol: symbol,
            ),
          ),
      ],
    );
  }
}