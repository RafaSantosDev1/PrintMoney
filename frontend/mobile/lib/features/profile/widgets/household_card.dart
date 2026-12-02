import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/user_profile.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Card for configuring how many people share the household budget context.
class HouseholdCard extends StatelessWidget {
  const HouseholdCard({
    super.key,
    required this.members,
    required this.onAddMember,
    required this.onRemoveMember,
  });

  final List<HouseholdMember> members;
  final VoidCallback onAddMember;
  final ValueChanged<String> onRemoveMember;

  @override
  Widget build(BuildContext context) {
    final countLabel = members.length == 1
        ? '1 pessoa'
        : '${members.length} pessoas';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.groups_outlined,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pessoas na gestão',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Contexto individual ou familiar',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: countLabel,
                foregroundColor: AppColors.primary,
                backgroundColor: AppColors.background,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Este número serve apenas para contextualizar o orçamento e as estatísticas futuras, sem qualquer monitorização individual.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < members.length; i++) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          members[i].name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        Text(
                          members[i].role,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                        ),
                      ],
                    ),
                  ),
                  if (members.length > 1)
                    IconButton(
                      tooltip: 'Remover ${members[i].name}',
                      onPressed: () => onRemoveMember(members[i].id),
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (i < members.length - 1) const SizedBox(height: 8),
          ],
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onAddMember,
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text('Adicionar pessoa'),
            ),
          ),
        ],
      ),
    );
  }
}
