import 'package:material_ui/material_ui.dart';
import 'package:print_money/data/models/budget_category.dart';

/// Contract prepared for future REST API or local persistence integration.
abstract interface class BudgetDataService {
  List<BudgetCategory> loadInitialCategories();
}

/// Provides realistic demonstration data for the 10 initial budget categories.
class DemoBudgetService implements BudgetDataService {
  const DemoBudgetService();

  @override
  List<BudgetCategory> loadInitialCategories() {
    return const [
      BudgetCategory(
        id: 'food',
        name: 'Alimentação',
        description: 'Supermercado, mercearia e refeições',
        icon: Icons.restaurant_outlined,
        color: Color(0xFF20B486),
        budgetLimit: 400,
        spentAmount: 275,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'housing',
        name: 'Despesas da casa',
        description: 'Renda, água, luz, gás e internet',
        icon: Icons.home_outlined,
        color: Color(0xFF3B82F6),
        budgetLimit: 750,
        spentAmount: 690,
        warningThresholdPercent: 85,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'transport',
        name: 'Transportes',
        description: 'Combustível, passes e deslocações',
        icon: Icons.directions_car_outlined,
        color: Color(0xFF0EA5E9),
        budgetLimit: 180,
        spentAmount: 112,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'health',
        name: 'Saúde',
        description: 'Farmácia, consultas e bem-estar',
        icon: Icons.favorite_outline,
        color: Color(0xFFE85D5D),
        budgetLimit: 120,
        spentAmount: 45,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'education',
        name: 'Educação',
        description: 'Livros, cursos e formação',
        icon: Icons.school_outlined,
        color: Color(0xFF8B5CF6),
        budgetLimit: 150,
        spentAmount: 60,
        warningThresholdPercent: 80,
        notificationsEnabled: false,
      ),
      BudgetCategory(
        id: 'leisure',
        name: 'Lazer',
        description: 'Cultura, passeios e tempo livre',
        icon: Icons.celebration_outlined,
        color: Color(0xFFF59E0B),
        budgetLimit: 140,
        spentAmount: 155,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'shopping',
        name: 'Compras',
        description: 'Vestuário, casa e compras pontuais',
        icon: Icons.shopping_bag_outlined,
        color: Color(0xFFEC4899),
        budgetLimit: 160,
        spentAmount: 84,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'subscriptions',
        name: 'Subscrições',
        description: 'Serviços digitais e mensalidades',
        icon: Icons.autorenew_outlined,
        color: Color(0xFF6366F1),
        budgetLimit: 65,
        spentAmount: 54,
        warningThresholdPercent: 80,
        notificationsEnabled: true,
      ),
      BudgetCategory(
        id: 'savings',
        name: 'Poupanças',
        description: 'Reserva pessoal e objetivos futuros',
        icon: Icons.savings_outlined,
        color: Color(0xFF10B981),
        budgetLimit: 350,
        spentAmount: 260,
        warningThresholdPercent: 90,
        notificationsEnabled: false,
      ),
      BudgetCategory(
        id: 'other',
        name: 'Outros',
        description: 'Despesas diversas e imprevistos',
        icon: Icons.category_outlined,
        color: Color(0xFF64748B),
        budgetLimit: 100,
        spentAmount: 30,
        warningThresholdPercent: 80,
        notificationsEnabled: false,
      ),
    ];
  }
}
