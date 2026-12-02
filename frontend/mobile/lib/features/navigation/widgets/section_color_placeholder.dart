import 'package:material_ui/material_ui.dart';
import 'package:print_money/features/navigation/controllers/navigation_controller.dart';

/// Colored placeholder view for each navigation section during prototyping.
class SectionColorPlaceholder extends StatelessWidget {
  const SectionColorPlaceholder({
    super.key,
    required this.section,
  });

  final NavSection section;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      key: ValueKey<String>('section_${section.label.toLowerCase()}'),
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      height: double.infinity,
      color: section.previewColor,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              section.selectedIcon,
              size: 64,
              color: Colors.black87,
            ),
            const SizedBox(height: 12),
            Text(
              section.label,
              style: textTheme.headlineMedium?.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
