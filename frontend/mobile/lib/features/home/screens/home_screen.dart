import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/home/controllers/home_controller.dart';
import 'package:print_money/features/home/widgets/api_status_card.dart';
import 'package:print_money/shared/widgets/app_scaffold.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.title,
    required this.apiBaseUrl,
    required this.controller,
  });

  final String title;
  final String apiBaseUrl;
  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return AppScaffold(
          title: title,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('You have pushed the button this many times:'),
                Text(
                  '${controller.counter}',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 24),
                ApiStatusCard(
                  apiBaseUrl: apiBaseUrl,
                  isLoading: controller.isCheckingHealth,
                  healthStatus: controller.healthStatus,
                  errorMessage: controller.errorMessage,
                  onCheckConnection: controller.checkBackendHealth,
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: controller.incrementCounter,
            tooltip: 'Increment',
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
