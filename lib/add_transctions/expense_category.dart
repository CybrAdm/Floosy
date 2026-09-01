import 'package:flutter/material.dart';
import 'package:flosy/data/transaction_model.dart';

class TransactionCategory {
  final String name;
  final String translationKey;
  final String emoji;
  final IconData icon;
  final Color color;

  const TransactionCategory(
    this.name,
    this.translationKey,
    this.emoji,
    this.icon,
    this.color,
  );
}

const List<TransactionCategory> kExpenseCategories = [
  TransactionCategory('Food', 'catFood', '🍔', Icons.restaurant, Color(0xFFFF6B6B)),
  TransactionCategory('Transport', 'catTransport', '🚗', Icons.directions_car, Color(0xFF26C6DA)),
  TransactionCategory('Shopping', 'catShopping', '🛍️', Icons.shopping_bag, Color(0xFF66BB6A)),
  TransactionCategory('Bills', 'catBills', '💡', Icons.receipt_long, Color(0xFFFFCA28)),
  TransactionCategory('Entertainment', 'catEntertainment', '🎮', Icons.sports_esports, Color(0xFFAB47BC)),
  TransactionCategory('Others', 'catOthers', '📦', Icons.category, Color(0xFF78909C)),
];

const List<TransactionCategory> kIncomeCategories = [
  TransactionCategory('Salary', 'catSalary', '💰', Icons.attach_money, Color(0xFF2ECC71)),
  TransactionCategory('Freelance', 'catFreelance', '💼', Icons.laptop_mac, Color(0xFF42A5F5)),
  TransactionCategory('Business', 'catBusiness', '🏢', Icons.business, Color(0xFF26C6DA)),
  TransactionCategory('Gift', 'catGift', '🎁', Icons.card_giftcard, Color(0xFFEC407A)),
  TransactionCategory('Investment', 'catInvestment', '📈', Icons.trending_up, Color(0xFF66BB6A)),
  TransactionCategory('OtherIncome', 'catOtherIncome', '💵', Icons.payments, Color(0xFFFFA726)),
];

List<TransactionCategory> categoriesFor(TransactionType type) {
  return type == TransactionType.income
      ? kIncomeCategories
      : kExpenseCategories;
}

IconData iconForCategory(String name, TransactionType type) {
  for (final category in categoriesFor(type)) {
    if (category.name.toLowerCase() == name.toLowerCase()) {
      return category.icon;
    }
  }
  return Icons.category;
}

String translationKeyForCategory(String name, TransactionType type) {
  for (final category in categoriesFor(type)) {
    if (category.name.toLowerCase() == name.toLowerCase()) {
      return category.translationKey;
    }
  }
  return 'uncategorized';
}