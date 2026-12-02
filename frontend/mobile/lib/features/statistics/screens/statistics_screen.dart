import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/statistics/widgets/stats_placeholder_card.dart';
import 'package:print_money/shared/themes/app_theme.dart';
import 'package:print_money/shared/widgets/app_card.dart';
import 'package:print_money/shared/widgets/section_header.dart';
import 'package:print_money/shared/widgets/status_badge.dart';

/// Visual placeholder structure for future financial statistics and charts.
///
/// No calculations or functional charts are implemented in this phase.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 680;

        final distributionCard = StatsPlaceholderCard(
          icon: Icons.pie_chart_outline,
          iconColor: AppColors.statisticsAccent,
          title: 'Distribuição por categoria',
          description:
              'Visualização futura da proporção de gastos entre as categorias do orçamento.',
          preview: _CategoryDistributionSkeleton(),
        );

        final comparisonCard = StatsPlaceholderCard(
          icon: Icons.bar_chart_outlined,
          iconColor: AppColors.positive,
          title: 'Despesas vs. Orçamento',
          description:
              'Comparação visual entre os valores definidos e os gastos registados.',
          preview: _ComparisonBarsSkeleton(),
        );

        final evolutionCard = StatsPlaceholderCard(
          icon: Icons.show_chart_outlined,
          iconColor: AppColors.primary,
          title: 'Evolução ao longo do tempo',
          description:
              'Tendência mensal para acompanhar a distribuição do dinheiro com clareza.',
          preview: _TimelineSkeleton(),
        );

        final monthlySummaryCard = StatsPlaceholderCard(
          icon: Icons.calendar_month_outlined,
          iconColor: AppColors.warning,
          title: 'Resumos mensais',
          description:
              'Indicadores agregados por mês para consulta rápida e organizada.',
          preview: _MonthlyKpiSkeleton(),
        );

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              children: [
                const SectionHeader(
                  title: 'Estatísticas',
                  subtitle: 'Consulta futura da distribuição e evolução dos gastos',
                ),
                const SizedBox(height: 18),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.stacked_line_chart,
                            color: AppColors.statisticsAccent,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Painel analítico',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Esta área está preparada para apresentar gráficos, comparações e resumos mensais numa fase seguinte.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const StatusBadge(
                        label: 'Em desenvolvimento',
                        foregroundColor: AppColors.info,
                        backgroundColor: AppColors.infoSurface,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (useTwoColumns) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: monthlySummaryCard),
                      const SizedBox(width: 14),
                      Expanded(child: distributionCard),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: comparisonCard),
                      const SizedBox(width: 14),
                      Expanded(child: evolutionCard),
                    ],
                  ),
                ] else ...[
                  monthlySummaryCard,
                  const SizedBox(height: 14),
                  distributionCard,
                  const SizedBox(height: 14),
                  comparisonCard,
                  const SizedBox(height: 14),
                  evolutionCard,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthlyKpiSkeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SkeletonKpiBox(
            label: 'Total mensal',
            accentColor: AppColors.primary,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _SkeletonKpiBox(
            label: 'Poupança',
            accentColor: AppColors.positive,
          ),
        ),
      ],
    );
  }
}

class _SkeletonKpiBox extends StatelessWidget {
  const _SkeletonKpiBox({
    required this.label,
    required this.accentColor,
  });

  final String label;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: 72,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.22),
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryDistributionSkeleton extends StatelessWidget {
  static const List<Color> _legendColors = [
    AppColors.positive,
    Color(0xFF3B82F6),
    AppColors.warning,
    AppColors.statisticsAccent,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.statisticsAccent.withValues(alpha: 0.30),
              width: 10,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            children: [
              for (var i = 0; i < _legendColors.length; i++) ...[
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _legendColors[i],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ],
                ),
                if (i < _legendColors.length - 1) const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _ComparisonBarsSkeleton extends StatelessWidget {
  static const List<double> _heights = [0.65, 0.90, 0.45, 0.78, 0.55];

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          for (var i = 0; i < _heights.length; i++)
            Container(
              width: 18,
              height: 58 * _heights[i],
              decoration: BoxDecoration(
                color: i == 1
                    ? AppColors.warning.withValues(alpha: 0.70)
                    : AppColors.positive.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(6),
              ),
            ),
        ],
      ),
    );
  }
}

class _TimelineSkeleton extends StatelessWidget {
  static const List<String> _months = ['Jan', 'Fev', 'Mar', 'Abr', 'Mai'];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            height: 3,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final month in _months)
                Text(
                  month,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textMuted,
                    fontSize: 11,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
