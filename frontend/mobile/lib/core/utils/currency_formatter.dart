/// Formats monetary values consistently across the UI.
class CurrencyFormatter {
  const CurrencyFormatter._();

  static String format(double amount, {String symbol = '€'}) {
    final isNegative = amount < 0;
    final absolute = amount.abs();
    final formatted = absolute.toStringAsFixed(2).replaceAll('.', ',');
    final prefix = isNegative ? '-' : '';
    return '$prefix$formatted $symbol';
  }
}
