export interface DefaultCategoryTemplate {
  slug: string;
  name: string;
  description: string;
  icon: string;
  colorHex: string;
  warningThresholdPercent: number;
  notificationsEnabled: boolean;
}

/**
 * The 10 initial categories created for a new user.
 * Limits default to 0 until the user defines their own budget values.
 */
export const DEFAULT_CATEGORIES: DefaultCategoryTemplate[] = [
  {
    slug: 'food',
    name: 'Alimentação',
    description: 'Supermercado, mercearia e refeições',
    icon: 'restaurant',
    colorHex: '#20B486',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'housing',
    name: 'Despesas da casa',
    description: 'Renda, água, luz, gás e internet',
    icon: 'home',
    colorHex: '#3B82F6',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'transport',
    name: 'Transportes',
    description: 'Combustível, passes e deslocações',
    icon: 'directions_car',
    colorHex: '#0EA5E9',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'health',
    name: 'Saúde',
    description: 'Farmácia, consultas e bem-estar',
    icon: 'favorite',
    colorHex: '#E85D5D',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'education',
    name: 'Educação',
    description: 'Livros, cursos e formação',
    icon: 'school',
    colorHex: '#8B5CF6',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'leisure',
    name: 'Lazer',
    description: 'Cultura, passeios e tempo livre',
    icon: 'celebration',
    colorHex: '#F59E0B',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'shopping',
    name: 'Compras',
    description: 'Vestuário, casa e compras pontuais',
    icon: 'shopping_bag',
    colorHex: '#EC4899',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'subscriptions',
    name: 'Subscrições',
    description: 'Serviços digitais e mensalidades',
    icon: 'autorenew',
    colorHex: '#6366F1',
    warningThresholdPercent: 80,
    notificationsEnabled: true,
  },
  {
    slug: 'savings',
    name: 'Poupanças',
    description: 'Reserva pessoal e objetivos futuros',
    icon: 'savings',
    colorHex: '#10B981',
    warningThresholdPercent: 80,
    notificationsEnabled: false,
  },
  {
    slug: 'other',
    name: 'Outros',
    description: 'Despesas diversas e imprevistos',
    icon: 'category',
    colorHex: '#64748B',
    warningThresholdPercent: 80,
    notificationsEnabled: false,
  },
];
