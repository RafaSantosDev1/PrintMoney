/// Represents a general or monthly overall budget persisted in the backend.
class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.name,
    required this.month,
    required this.totalLimit,
    this.notes,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Orçamento Mensal',
      month: (json['month'] as String?) ?? 'general',
      totalLimit: (json['totalLimit'] as num?)?.toDouble() ?? 0.0,
      notes: json['notes'] as String?,
    );
  }

  final String id;
  final String name;
  final String month;
  final double totalLimit;
  final String? notes;
}
