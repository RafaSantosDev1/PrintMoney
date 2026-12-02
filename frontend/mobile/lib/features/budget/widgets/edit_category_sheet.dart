import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/data/models/category_visuals.dart';
import 'package:print_money/shared/themes/app_theme.dart';

typedef SaveCategoryFormCallback =
    Future<void> Function({
      required String name,
      required String description,
      required String iconKey,
      required String colorHex,
      required double budgetLimit,
      required int warningThresholdPercent,
      required bool notificationsEnabled,
    });

/// Modal bottom sheet for creating or editing a budget category,
/// including icon, color, monthly limit, warning threshold, notifications,
/// and optional deletion with confirmation.
class EditCategorySheet extends StatefulWidget {
  const EditCategorySheet({
    super.key,
    this.category,
    required this.currencySymbol,
    required this.defaultWarningThreshold,
    required this.onSave,
    this.onDelete,
  });

  final BudgetCategory? category;
  final String currencySymbol;
  final int defaultWarningThreshold;
  final SaveCategoryFormCallback onSave;
  final Future<void> Function()? onDelete;

  @override
  State<EditCategorySheet> createState() => _EditCategorySheetState();
}

class _EditCategorySheetState extends State<EditCategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _budgetController;
  late String _iconKey;
  late String _colorHex;
  late int _warningThreshold;
  late bool _notificationsEnabled;
  bool _submitting = false;

  bool get _isEditing => widget.category != null;

  @override
  void initState() {
    super.initState();
    final cat = widget.category;
    _nameController = TextEditingController(text: cat?.name ?? '');
    _descriptionController = TextEditingController(
      text: cat?.description ?? '',
    );
    _budgetController = TextEditingController(
      text: cat != null && cat.budgetLimit > 0
          ? cat.budgetLimit.toStringAsFixed(2)
          : '',
    );
    _iconKey = cat?.iconKey ?? CategoryVisuals.availableIconKeys.first;
    _colorHex = cat?.colorHex ?? CategoryVisuals.availableColorHexes.first;
    _warningThreshold =
        (cat?.warningThresholdPercent ?? widget.defaultWarningThreshold).clamp(
          50,
          95,
        );
    _notificationsEnabled = cat?.notificationsEnabled ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  double? _parseBudgetLimit(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 0;
    }
    final normalized = trimmed.replaceAll(',', '.');
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0) {
      return null;
    }
    return parsed;
  }

  Future<void> _handleSave() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final budgetLimit = _parseBudgetLimit(_budgetController.text) ?? 0;
    setState(() => _submitting = true);
    await widget.onSave(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      iconKey: _iconKey,
      colorHex: _colorHex,
      budgetLimit: budgetLimit,
      warningThresholdPercent: _warningThreshold,
      notificationsEnabled: _notificationsEnabled,
    );
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleDelete(BuildContext context) async {
    final onDelete = widget.onDelete;
    final category = widget.category;
    if (onDelete == null || category == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final displayName = l10n.localizedCategoryName(
      category.slug,
      category.name,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.confirmDeleteCategoryTitle),
        content: Text(l10n.confirmDeleteCategoryBody(displayName)),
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
    final selectedColor = CategoryVisuals.colorFromHex(_colorHex);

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
                      color: selectedColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      CategoryVisuals.iconFromKey(_iconKey),
                      color: selectedColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _isEditing ? l10n.editCategory : l10n.addCategory,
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
                controller: _nameController,
                decoration: InputDecoration(labelText: l10n.nameLabel),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? l10n.requiredField
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: InputDecoration(
                  labelText: '${l10n.descriptionLabel} (${l10n.optional})',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _budgetController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: '${l10n.limitLabel} (${widget.currencySymbol})',
                  hintText: '0.00',
                ),
                validator: (value) {
                  if (_parseBudgetLimit(value ?? '') == null) {
                    return l10n.invalidAmount;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text(
                l10n.iconLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final key in CategoryVisuals.availableIconKeys)
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () => setState(() => _iconKey = key),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _iconKey == key
                              ? selectedColor.withValues(alpha: 0.18)
                              : tokens.surfaceAlt,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: _iconKey == key
                                ? selectedColor
                                : tokens.border,
                            width: _iconKey == key ? 1.5 : 1,
                          ),
                        ),
                        child: Icon(
                          CategoryVisuals.iconFromKey(key),
                          size: 20,
                          color: _iconKey == key
                              ? selectedColor
                              : tokens.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.colorLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final hex in CategoryVisuals.availableColorHexes)
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => setState(() => _colorHex = hex),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: CategoryVisuals.colorFromHex(hex),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorHex == hex
                                ? tokens.textPrimary
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: _colorHex == hex
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                l10n.alertFromPercent(_warningThreshold),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Slider(
                value: _warningThreshold.toDouble(),
                min: 50,
                max: 95,
                divisions: 9,
                activeColor: tokens.accent,
                label: '$_warningThreshold%',
                onChanged: (value) {
                  setState(() => _warningThreshold = value.round());
                },
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _notificationsEnabled,
                title: Text(l10n.categoryNotifications),
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                },
              ),
              const SizedBox(height: 14),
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
