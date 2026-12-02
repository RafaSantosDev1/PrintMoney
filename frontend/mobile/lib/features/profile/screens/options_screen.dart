import 'package:material_ui/material_ui.dart';
import 'package:print_money/core/l10n/app_localizations.dart';
import 'package:print_money/features/profile/controllers/profile_controller.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';

/// Settings screen opened from Profile > Options:
/// Language (PT/EN), Appearance (Light/Dark/System), Notifications, and Display.
class OptionsScreen extends StatelessWidget {
  const OptionsScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.optionsTitle)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final prefs = controller.preferences;
          final notif = prefs.notifications;

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  // Language
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OptionHeader(
                          icon: Icons.language_outlined,
                          title: l10n.languageSection,
                          subtitle: l10n.languageSubtitle,
                        ),
                        const SizedBox(height: 14),
                        SegmentedButton<String>(
                          segments: [
                            ButtonSegment<String>(
                              value: 'pt',
                              label: Text(l10n.portuguese),
                            ),
                            ButtonSegment<String>(
                              value: 'en',
                              label: Text(l10n.english),
                            ),
                          ],
                          selected: {prefs.languageCode},
                          onSelectionChanged: (selection) {
                            controller.setLanguage(selection.first);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Appearance (Light / Dark / System)
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OptionHeader(
                          icon: Icons.palette_outlined,
                          title: l10n.appearanceSection,
                          subtitle: l10n.appearanceSubtitle,
                        ),
                        const SizedBox(height: 14),
                        SegmentedButton<ThemeMode>(
                          segments: [
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              icon: const Icon(
                                Icons.light_mode_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.themeLight),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              icon: const Icon(
                                Icons.dark_mode_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.themeDark),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.system,
                              icon: const Icon(
                                Icons.settings_brightness_outlined,
                                size: 18,
                              ),
                              label: Text(l10n.themeSystem),
                            ),
                          ],
                          selected: {prefs.themeMode},
                          onSelectionChanged: (selection) {
                            controller.setThemeMode(selection.first);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Notifications
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OptionHeader(
                          icon: Icons.notifications_outlined,
                          title: l10n.notificationsSection,
                          subtitle: l10n.notificationsSubtitle,
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: notif.enabled,
                          title: Text(l10n.enableNotifications),
                          onChanged: (value) {
                            controller.updateNotifications(
                              notif.copyWith(enabled: value),
                            );
                          },
                        ),
                        const Divider(height: 1),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: notif.notifyOnApproach,
                          title: Text(l10n.notifyApproach),
                          onChanged: notif.enabled
                              ? (value) {
                                  controller.updateNotifications(
                                    notif.copyWith(notifyOnApproach: value),
                                  );
                                }
                              : null,
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: notif.notifyOnReach,
                          title: Text(l10n.notifyReach),
                          onChanged: notif.enabled
                              ? (value) {
                                  controller.updateNotifications(
                                    notif.copyWith(notifyOnReach: value),
                                  );
                                }
                              : null,
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: notif.notifyOnExceed,
                          title: Text(l10n.notifyExceed),
                          onChanged: notif.enabled
                              ? (value) {
                                  controller.updateNotifications(
                                    notif.copyWith(notifyOnExceed: value),
                                  );
                                }
                              : null,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.defaultThresholdLabel(
                            notif.defaultWarningThreshold,
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: tokens.textPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Slider(
                          value: notif.defaultWarningThreshold.toDouble(),
                          min: 50,
                          max: 95,
                          divisions: 9,
                          activeColor: tokens.accent,
                          label: '${notif.defaultWarningThreshold}%',
                          onChanged: notif.enabled
                              ? (value) {
                                  controller.updateNotifications(
                                    notif.copyWith(
                                      defaultWarningThreshold: value.round(),
                                    ),
                                  );
                                }
                              : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Display & Currency
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _OptionHeader(
                          icon: Icons.tune_outlined,
                          title: l10n.displaySection,
                          subtitle: l10n.currencyLabel,
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _CurrencyOptionChip(
                              label: 'EUR (€)',
                              selected: prefs.currencyCode == 'EUR',
                              onSelected: () => controller.setCurrency(
                                code: 'EUR',
                                symbol: '€',
                              ),
                            ),
                            _CurrencyOptionChip(
                              label: 'USD (\$)',
                              selected: prefs.currencyCode == 'USD',
                              onSelected: () => controller.setCurrency(
                                code: 'USD',
                                symbol: '\$',
                              ),
                            ),
                            _CurrencyOptionChip(
                              label: 'BRL (R\$)',
                              selected: prefs.currencyCode == 'BRL',
                              onSelected: () => controller.setCurrency(
                                code: 'BRL',
                                symbol: 'R\$',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: prefs.showPercentages,
                          title: Text(l10n.showPercentages),
                          onChanged: controller.toggleShowPercentages,
                        ),
                        SwitchListTile.adaptive(
                          contentPadding: EdgeInsets.zero,
                          value: prefs.compactCategoryCards,
                          title: Text(l10n.compactCategories),
                          onChanged: controller.toggleCompactCategoryCards,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OptionHeader extends StatelessWidget {
  const _OptionHeader({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: tokens.accent.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: tokens.accent, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: tokens.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: tokens.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CurrencyOptionChip extends StatelessWidget {
  const _CurrencyOptionChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = AppThemeTokens.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: tokens.accent,
      backgroundColor: tokens.surfaceAlt,
      labelStyle: TextStyle(
        color: selected
            ? (tokens.isDark ? AppColors.darkBackground : Colors.white)
            : tokens.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: selected ? tokens.accent : tokens.border),
      showCheckmark: false,
      onSelected: (_) => onSelected(),
    );
  }
}
