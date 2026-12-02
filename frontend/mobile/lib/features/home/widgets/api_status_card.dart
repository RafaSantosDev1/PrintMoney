import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/health_status.dart';

/// Displays the current connectivity state between Flutter and the REST API.
class ApiStatusCard extends StatelessWidget {
  const ApiStatusCard({
    super.key,
    required this.apiBaseUrl,
    required this.isLoading,
    required this.healthStatus,
    required this.errorMessage,
    required this.onCheckConnection,
  });

  final String apiBaseUrl;
  final bool isLoading;
  final HealthStatus? healthStatus;
  final String? errorMessage;
  final VoidCallback onCheckConnection;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Backend API', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              apiBaseUrl,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            if (isLoading)
              const LinearProgressIndicator()
            else if (healthStatus != null)
              Text(
                'Status: ${healthStatus!.status.toUpperCase()} '
                '(${healthStatus!.environment})',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              )
            else if (errorMessage != null)
              Text(
                errorMessage!,
                style: textTheme.bodyMedium?.copyWith(color: colorScheme.error),
              )
            else
              Text(
                'Not checked yet.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: isLoading ? null : onCheckConnection,
              child: const Text('Check API connection'),
            ),
          ],
        ),
      ),
    );
  }
}
