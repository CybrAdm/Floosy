abstract class CurrencyState{
  final String symbol;
  final String code;
  const CurrencyState({required this.symbol,required this.code});
}

class UsdCurrency extends CurrencyState{
  const UsdCurrency():super(symbol: '\$',code: 'USD');
}

class EgyCurrency extends CurrencyState{
  const EgyCurrency():super(symbol: 'ج.م',code: 'EGP');
}


class EurCurrency extends CurrencyState{
  const EurCurrency():super(symbol: '€',code: 'EUR');
}

abstract class LanguageState {
  final String code;
  final String label;
  const LanguageState({required this.code, required this.label});
}

class EnglishLanguage extends LanguageState {
  const EnglishLanguage() : super(code: 'en', label: 'English');
}

class ArabicLanguage extends LanguageState {
  const ArabicLanguage() : super(code: 'ar', label: 'العربية');
}

abstract class BudgetState {
  final double budgetLimit;
  final double spent;

  const BudgetState({required this.budgetLimit, required this.spent});
}

class BudgetNormal extends BudgetState {
  const BudgetNormal({required super.budgetLimit, required super.spent});
}

class BudgetWarning extends BudgetState {
  const BudgetWarning({required super.budgetLimit, required super.spent});
}

class BudgetExceeded extends BudgetState {
  const BudgetExceeded({required super.budgetLimit, required super.spent});
}
class ProfileState {
  final String name;
  final String? imagePath;

  const ProfileState({required this.name, this.imagePath});

  ProfileState copyWith({String? name, String? imagePath}) {
    return ProfileState(
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
    );
  }
}
