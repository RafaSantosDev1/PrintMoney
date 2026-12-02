import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';
import 'package:print_money/shared/themes/app_theme.dart';

typedef SaveCategoryCallback =
    void Function({
      required double budgetLimit,
      required double spentAmount,
      required int warningThresholdPercent,
      required bool notificationsEnabled,
    });

/// Modal bottom sheet for editing a category's budget limit, spent demo value,
/// alert threshold, and notification toggle.
class EditCategorySheet extends StatefulWidget {
  const EditCategorySheet({
    super.key,
    required this.category,
    required this.currencySymbol,
    required this.onSave,
  });

  final BudgetCategory category;
  final String currencySymbol;
  final SaveCategoryCallback onSave;

  @override
  State<EditCategorySheet> createState() => _EditCategorySheetState();
}

class _EditCategorySheetState extends State<EditCategorySheet> {
  late final TextEditingController _budgetController;
  late final TextEditingController _spentController;
  late int _warningThreshold;
  late bool _notificationsEnabled;

  @override
  void initState() {
    super.initState();
    _budgetController = TextEditingController(
      text: widget.category.budgetLimit.toStringAsFixed(2),
    );
    _spentController = TextEditingController(
      text: widget.category.spentAmount.toStringAsFixed(2),
    );
    _warningThreshold = widget.category.warningThresholdPercent;
    _notificationsEnabled = widget.category.notificationsEnabled;
  }

  @override
  void dispose() {
    _budgetController.dispose();
    _spentController.dispose();
    super.dispose();
  }

  double _parseAmount(String raw, double fallback) {
    final normalized = raw.trim().replaceAll(',', '.');
    return double.tryParse(normalized) ?? fallback;
  }

  void _handleSave() {
    final budgetLimit = _parseAmount(
      _budgetController.text,
      widget.category.budgetLimit,
    );
    final spentAmount = _parseAmount(
      _spentController.text,
      widget.category.spentAmount,
    );

    widget.onSave(
      budgetLimit: budgetLimit,
      spentAmount: spentAmount,
      warningThresholdPercent: _warningThreshold,
      notificationsEnabled: _notificationsEnabled,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 24 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: widget.category.color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    widget.category.icon,
                    color: widget.category.color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.category.name,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Configurar limite e alertas informativos',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _budgetController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Orçamento mensal (${widget.currencySymbol})',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _spentController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Valor utilizado de demonstração (${widget.currencySymbol})',
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Avisar quando atingir $_warningThreshold% do limite',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Slider(
              value: _warningThreshold.toDouble(),
              min: 50,
              max: 95,
              divisions: 9,
              activeColor: AppColors.primary,
              label: '$_warningThreshold%',
              onChanged: (value) {
                setState(() => _warningThreshold = value.round());
              },
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _notificationsEnabled,
              title: const Text('Notificações desta categoria'),
              subtitle: const Text(
                'Mostrar alertas visuais ao aproximar ou ultrapassar o limite',
              ),
              onChanged: (value) {
                setState(() => _notificationsEnabled = value);
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _handleSave,
                child: const Text('Guardar alterações'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
