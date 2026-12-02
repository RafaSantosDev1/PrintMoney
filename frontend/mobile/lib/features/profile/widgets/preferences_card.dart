import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Card containing general application preferences and display toggles.
class PreferencesCard extends StatelessWidget {
  const PreferencesCard({
    super.key,
    required this.preferences,
    required this.onCurrencySelected,
    required this.onToggleGlobalAlerts,
    required this.onTogglePercentages,
    required this.onToggleCompactCards,
  });

  final AppPreferences preferences;
  final void Function(String code, String symbol) onCurrencySelected;
  final ValueChanged<bool> onToggleGlobalAlerts;
  final ValueChanged<bool> onTogglePercentages;
  final ValueChanged<bool> onToggleCompactCards;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Preferências da aplicação',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Personaliza a apresentação e os alertas informativos',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Moeda de apresentação',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _CurrencyChip(
                label: 'EUR (€)',
                selected: preferences.currencyCode == 'EUR',
                onSelected: () => onCurrencySelected('EUR', '€'),
              ),
              _CurrencyChip(
                label: 'USD (\$)',
                selected: preferences.currencyCode == 'USD',
                onSelected: () => onCurrencySelected('USD', '\$'),
              ),
              _CurrencyChip(
                label: 'BRL (R\$)',
                selected: preferences.currencyCode == 'BRL',
                onSelected: () => onCurrencySelected('BRL', 'R\$'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: preferences.globalLimitAlerts,
            title: const Text('Alertas de limites'),
            subtitle: const Text(
              'Exibir avisos quando uma categoria se aproxima ou ultrapassa o limite',
            ),
            onChanged: onToggleGlobalAlerts,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: preferences.showPercentages,
            title: const Text('Mostrar percentagens'),
            subtitle: const Text(
              'Apresentar a percentagem utilizada nos cartões de orçamento',
            ),
            onChanged: onTogglePercentages,
          ),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            value: preferences.compactCategoryCards,
            title: const Text('Vista compacta de categorias'),
            subtitle: const Text(
              'Ocultar descrições longas para ver mais categorias no ecrã',
            ),
            onChanged: onToggleCompactCards,
          ),
        ],
      ),
    );
  }
}

class _CurrencyChip extends StatelessWidget {
  const _CurrencyChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppColors.primary,
      backgroundColor: AppColors.background,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.primary,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(
        color: selected ? AppColors.primary : AppColors.border,
      ),
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}
