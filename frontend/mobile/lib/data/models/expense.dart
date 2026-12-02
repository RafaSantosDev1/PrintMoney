import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/category_visuals.dart';

/// Represents a manually registered expense persisted in the backend.
class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.categoryId,
    required this.date,
    this.categoryName = '',
    this.categoryIconKey = 'category',
    this.categoryColorHex = '#64748B',
    this.personId,
    this.personName,
    this.notes,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    final categoryMap = json['category'] as Map<String, dynamic>?;
    final personMap = json['person'] as Map<String, dynamic>?;

    return Expense(
      id: (json['id'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      categoryId: (json['categoryId'] as String?) ?? '',
      categoryName: (categoryMap?['name'] as String?) ?? '',
      categoryIconKey: (categoryMap?['icon'] as String?) ?? 'category',
      categoryColorHex: (categoryMap?['colorHex'] as String?) ?? '#64748B',
      personId: json['personId'] as String?,
      personName: personMap?['name'] as String?,
      date:
          DateTime.tryParse((json['date'] as String?) ?? '')?.toLocal() ??
          DateTime.now(),
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String description;
  final double amount;
  final String categoryId;
  final String categoryName;
  final String categoryIconKey;
  final String categoryColorHex;
  final String? personId;
  final String? personName;
  final DateTime date;
  final String? notes;

  IconData get categoryIcon => CategoryVisuals.iconFromKey(categoryIconKey);
  Color get categoryColor => CategoryVisuals.colorFromHex(categoryColorHex);
}
