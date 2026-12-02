import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/expense.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';

typedef SaveExpenseFormCallback =
    Future<void> Function({
      required String description,
      required double amount,
      required String categoryId,
      required DateTime date,
      String? personId,
      String? personName,
      String? notes,
    });

/// Modal bottom sheet for manually adding or editing an expense.
class ExpenseFormSheet extends StatefulWidget {
  const ExpenseFormSheet({
    super.key,
    this.existing,
    required this.categories,
    required this.members,
    required this.currencySymbol,
    required this.onSave,
    this.onDelete,
  });

  final Expense? existing;
  final List<BudgetCategory> categories;
  final List<HouseholdMember> members;
  final String currencySymbol;
  final SaveExpenseFormCallback onSave;
  final Future<void> Function()? onDelete;

  @override
  State<ExpenseFormSheet> createState() => _ExpenseFormSheetState();
}

class _ExpenseFormSheetState extends State<ExpenseFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _descriptionController;
  late final TextEditingController _amountController;
  late final TextEditingController _notesController;
  late String _selectedCategoryId;
  late DateTime _selectedDate;
  String? _selectedPersonId;
  bool _submitting = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final exp = widget.existing;
    _descriptionController = TextEditingController(
      text: exp?.description ?? '',
    );
    _amountController = TextEditingController(
      text: exp != null ? exp.amount.toStringAsFixed(2) : '',
    );
    _notesController = TextEditingController(text: exp?.notes ?? '');

    final existingCategoryStillPresent =
        exp != null && widget.categories.any((c) => c.id == exp.categoryId);
    _selectedCategoryId = existingCategoryStillPresent
        ? exp.categoryId
        : (widget.categories.isNotEmpty ? widget.categories.first.id : '');

    _selectedDate = exp?.date ?? DateTime.now();

    final existingPersonStillPresent =
        exp?.personId != null &&
        widget.members.any((m) => m.id == exp!.personId);
    _selectedPersonId = existingPersonStillPresent ? exp?.personId : null;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  double? _parsePositiveAmount(String raw) {
    final normalized = raw.trim().replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDate.hour,
          _selectedDate.minute,
        );
      });
    }
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final amount = _parsePositiveAmount(_amountController.text);
    if (amount == null || _selectedCategoryId.isEmpty) {
      return;
    }

    String? personName;
    if (_selectedPersonId != null) {
      for (final member in widget.members) {
        if (member.id == _selectedPersonId) {
          personName = member.name;
          break;
        }
      }
    }

    setState(() => _submitting = true);
    await widget.onSave(
      description: _descriptionController.text.trim(),
      amount: amount,
      categoryId: _selectedCategoryId,
      date: _selectedDate,
      personId: _selectedPersonId,
      personName: personName,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    final onDelete = widget.onDelete;
    final exp = widget.existing;
    if (onDelete == null || exp == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteExpenseTitle),
        content: Text(l10n.confirmDeleteExpenseBody(exp.description)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.danger,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() => _submitting = true);
    await onDelete();
    if (mounted) {
      Navigator.of(this.context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.positive.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.positive,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isEditing ? l10n.editExpense : l10n.addExpense,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: tokens.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (_isEditing && widget.onDelete != null)
                    IconButton(
                      tooltip: l10n.delete,
                      onPressed: _submitting
                          ? null
                          : () => _handleDelete(context),
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.danger,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _descriptionController,
                autofocus: !_isEditing,
                decoration: InputDecoration(labelText: l10n.descriptionLabel),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.amountLabel} (${widget.currencySymbol})',
                  hintText: '0.00',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  final normalized = value.trim().replaceAll(',', '.');
                  final parsed = double.tryParse(normalized);
                  if (parsed == null) {
                    return l10n.invalidAmount;
                  }
                  if (parsed <= 0) {
                    return l10n.positiveAmountRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategoryId.isEmpty
                    ? null
                    : _selectedCategoryId,
                decoration: InputDecoration(labelText: l10n.categoryLabel),
                items: [
                  for (final cat in widget.categories)
                    DropdownMenuItem<String>(
                      value: cat.id,
                      child: Row(
                        children: [
                          Icon(cat.icon, size: 18, color: cat.color),
                          const SizedBox(width: 8),
                          Text(l10n.localizedCategoryName(cat.slug, cat.name)),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategoryId = value);
                  }
                },
                validator: (value) => (value == null || value.isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => _pickDate(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: l10n.dateLabel,
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    l10n.formatDate(_selectedDate),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
              ),
              if (widget.members.isNotEmpty) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  initialValue: _selectedPersonId,
                  decoration: InputDecoration(
                    labelText: l10n.personOptionalLabel,
                  ),
                  items: [
                    DropdownMenuItem<String?>(
                      value: null,
                      child: Text(l10n.none),
                    ),
                    for (final member in widget.members)
                      DropdownMenuItem<String?>(
                        value: member.id,
                        child: Text(member.name),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedPersonId = value);
                  },
                ),
              ],
              const SizedBox(height: 12),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l10n.notesOptionalLabel,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l10n.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submitting ? null : _handleSave,
                      child: Text(_isEditing ? l10n.saveChanges : l10n.add),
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
