import 'package:material_ui/material_ui.dart';

/// Immutable configuration for a bottom navigation destination.
class NavSection {
  const NavSection({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Manages the active tab index across the 3 main sections:
/// Perfil (0), Orçamento (1 — default), and Estatísticas (2).
class NavigationController extends ChangeNotifier {
  NavigationController({
    List<NavSection>? sections,
    int initialIndex = 1,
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
      id: 'profile',
      label: 'Perfil',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
    ),
    NavSection(
      id: 'budget',
      label: 'Orçamento',
      icon: Icons.account_balance_wallet_outlined,
      selectedIcon: Icons.account_balance_wallet,
    ),
    NavSection(
      id: 'statistics',
      label: 'Estatísticas',
      icon: Icons.pie_chart_outline,
      selectedIcon: Icons.pie_chart,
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
