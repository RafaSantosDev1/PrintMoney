import 'package:material_ui/material_ui.dart';

/// Immutable configuration for a bottom navigation destination.
class NavSection {
  const NavSection({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.previewColor,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final Color previewColor;
}

/// Manages the active tab index for the bottom navigation shell.
class NavigationController extends ChangeNotifier {
  NavigationController({
    List<NavSection>? sections,
    int initialIndex = 0,
  }) : sections = List.unmodifiable(sections ?? defaultSections),
       _currentIndex = initialIndex {
    if (this.sections.isEmpty) {
      throw ArgumentError('NavigationController requires at least one section.');
    }
    if (initialIndex < 0 || initialIndex >= this.sections.length) {
      throw RangeError.index(initialIndex, this.sections, 'initialIndex');
    }
  }

  static const List<NavSection> defaultSections = [
    NavSection(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      previewColor: Color(0xFFB2DFDB),
    ),
    NavSection(
      label: 'Activity',
      icon: Icons.swap_horiz_outlined,
      selectedIcon: Icons.swap_horiz,
      previewColor: Color(0xFFFFECB3),
    ),
    NavSection(
      label: 'Portfolio',
      icon: Icons.pie_chart_outline,
      selectedIcon: Icons.pie_chart,
      previewColor: Color(0xFFC5CAE9),
    ),
    NavSection(
      label: 'Profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      previewColor: Color(0xFFFFCDD2),
    ),
  ];

  final List<NavSection> sections;
  int _currentIndex;

  int get currentIndex => _currentIndex;
  NavSection get currentSection => sections[_currentIndex];

  void selectIndex(int index) {
    if (index < 0 || index >= sections.length || index == _currentIndex) {
      return;
    }
    _currentIndex = index;
    notifyListeners();
  }
}
