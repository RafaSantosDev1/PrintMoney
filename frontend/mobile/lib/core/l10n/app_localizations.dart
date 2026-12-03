import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Complete Portuguese (`pt`) and English (`en`) localization for PrintMoney.
class AppLocalizations {
  const AppLocalizations(this.locale);

  final Locale locale;

  static const List<Locale> supportedLocales = [
    Locale('pt'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    final result = Localizations.of<AppLocalizations>(
      context,
      AppLocalizations,
    );
    return result ?? const AppLocalizations(Locale('pt'));
  }

  bool get isPortuguese => locale.languageCode.toLowerCase().startsWith('pt');

  String formatDate(DateTime date) {
    final localeName = isPortuguese ? 'pt' : 'en';
    return DateFormat('dd/MM/yyyy', localeName).format(date);
  }

  String formatMonth(String yyyyMm) {
    final parts = yyyyMm.split('-');
    if (parts.length != 2) {
      return yyyyMm;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null) {
      return yyyyMm;
    }
    final date = DateTime(year, month);
    return DateFormat('MMM yyyy', isPortuguese ? 'pt' : 'en').format(date);
  }

  // Navigation
  String get navProfile => isPortuguese ? 'Perfil' : 'Profile';
  String get navBudget => isPortuguese ? 'Orçamento' : 'Budget';
  String get navStatistics => isPortuguese ? 'Estatísticas' : 'Statistics';

  // Common actions
  String get save => isPortuguese ? 'Guardar' : 'Save';
  String get saveChanges =>
      isPortuguese ? 'Guardar alterações' : 'Save changes';
  String get cancel => isPortuguese ? 'Cancelar' : 'Cancel';
  String get delete => isPortuguese ? 'Eliminar' : 'Delete';
  String get edit => isPortuguese ? 'Editar' : 'Edit';
  String get add => isPortuguese ? 'Adicionar' : 'Add';
  String get retry => isPortuguese ? 'Tentar novamente' : 'Try again';
  String get refresh => isPortuguese ? 'Atualizar' : 'Refresh';
  String get confirm => isPortuguese ? 'Confirmar' : 'Confirm';
  String get close => isPortuguese ? 'Fechar' : 'Close';
  String get optional => isPortuguese ? 'Opcional' : 'Optional';
  String get none => isPortuguese ? 'Nenhuma' : 'None';
  String get loading => isPortuguese ? 'A carregar...' : 'Loading...';

  // Connection & feedback messages
  String get backendOfflineBanner => isPortuguese
      ? 'Sem ligação ao servidor local. Verifica se o backend está a correr e tenta novamente.'
      : 'Unable to reach the local backend server. Check that it is running and try again.';
  String get savedSuccessfully => isPortuguese
      ? 'Alterações guardadas com sucesso.'
      : 'Changes saved successfully.';
  String get deletedSuccessfully => isPortuguese
      ? 'Registo eliminado com sucesso.'
      : 'Record deleted successfully.';
  String get addedSuccessfully => isPortuguese
      ? 'Registo adicionado com sucesso.'
      : 'Record added successfully.';
  String get dataResetSuccess => isPortuguese
      ? 'Os teus dados foram eliminados e reiniciados.'
      : 'Your data has been deleted and reset.';

  // Profile screen
  String get profileTitle => isPortuguese ? 'Perfil' : 'Profile';
  String get profileSubtitle => isPortuguese
      ? 'Informações pessoais, grupo e definições da aplicação'
      : 'Personal details, household group, and app settings';
  String get editProfile => isPortuguese ? 'Editar perfil' : 'Edit profile';
  String get nameLabel => isPortuguese ? 'Nome' : 'Name';
  String get descriptionLabel => isPortuguese ? 'Descrição' : 'Description';
  String get requiredField =>
      isPortuguese ? 'Este campo é obrigatório.' : 'This field is required.';
  String get invalidAmount => isPortuguese
      ? 'Introduz um valor numérico válido.'
      : 'Enter a valid numeric amount.';
  String get positiveAmountRequired => isPortuguese
      ? 'O valor deve ser superior a zero.'
      : 'Amount must be greater than zero.';
  String monthlyCycleDay(int day) => isPortuguese
      ? 'Início do ciclo mensal: dia $day'
      : 'Monthly cycle starts on day $day';
  String get householdTitle =>
      isPortuguese ? 'Pessoas na gestão' : 'People in budget';
  String get householdSubtitle => isPortuguese
      ? 'Contexto individual ou familiar'
      : 'Individual or household context';
  String get householdInfoNote => isPortuguese
      ? 'O número de pessoas serve apenas para contextualizar os orçamentos e as estatísticas, sem monitorização individual.'
      : 'The number of people is only used to contextualize budgets and statistics, with no individual monitoring.';
  String peopleCount(int count) => isPortuguese
      ? (count == 1 ? '1 pessoa' : '$count pessoas')
      : (count == 1 ? '1 person' : '$count people');
  String get addPerson =>
      isPortuguese ? 'Adicionar pessoa' : 'Add person';
  String get editPerson => isPortuguese ? 'Editar pessoa' : 'Edit person';
  String get roleLabel =>
      isPortuguese ? 'Relação (ex.: Familiar, Titular)' : 'Role (e.g. Family, Owner)';
  String get confirmDeletePersonTitle =>
      isPortuguese ? 'Remover pessoa?' : 'Remove person?';
  String confirmDeletePersonBody(String name) => isPortuguese
      ? 'Queres remover "$name" do grupo? As despesas já registadas não serão apagadas.'
      : 'Remove "$name" from the group? Existing recorded expenses will not be deleted.';
  String get atLeastOnePersonNotice => isPortuguese
      ? 'É necessário manter pelo menos uma pessoa no perfil.'
      : 'At least one person must remain in the profile.';

  // Profile menu buttons
  String get optionsTitle => isPortuguese ? 'Opções' : 'Options';
  String get optionsSubtitle => isPortuguese
      ? 'Idioma, aparência (claro/escuro) e notificações'
      : 'Language, appearance (light/dark), and notifications';
  String get privacyTitle =>
      isPortuguese ? 'Privacidade e Dados' : 'Privacy & Data';
  String get privacySubtitle => isPortuguese
      ? 'Transparência sobre os teus dados e eliminação de conta'
      : 'Transparency about your data and data deletion';
  String get faqTitle =>
      isPortuguese ? 'Questões Frequentes' : 'Frequently Asked Questions';
  String get faqSubtitle => isPortuguese
      ? 'Respostas rápidas sobre o funcionamento da aplicação'
      : 'Quick answers about how the application works';

  // Options screen
  String get languageSection => isPortuguese ? 'Idioma' : 'Language';
  String get languageSubtitle => isPortuguese
      ? 'Alterar o idioma de toda a aplicação'
      : 'Change the language across the entire application';
  String get portuguese => 'Português';
  String get english => 'English';

  String get appearanceSection => isPortuguese ? 'Aparência' : 'Appearance';
  String get appearanceSubtitle => isPortuguese
      ? 'A preferência é guardada e mantida ao reiniciar a aplicação'
      : 'Your selection is saved and kept when restarting the app';
  String get themeLight => isPortuguese ? 'Claro' : 'Light';
  String get themeDark => isPortuguese ? 'Escuro' : 'Dark';
  String get themeSystem => isPortuguese ? 'Sistema' : 'System';

  String get notificationsSection =>
      isPortuguese ? 'Notificações' : 'Notifications';
  String get notificationsSubtitle => isPortuguese
      ? 'Alertas informativos sobre os limites que definiste'
      : 'Informative alerts about the budget limits you set';
  String get enableNotifications =>
      isPortuguese ? 'Ativar notificações' : 'Enable notifications';
  String get notifyApproach =>
      isPortuguese ? 'Aproximação do limite' : 'Approaching limit';
  String get notifyReach =>
      isPortuguese ? 'Atingir o limite (100%)' : 'Reaching limit (100%)';
  String get notifyExceed =>
      isPortuguese ? 'Ultrapassar o limite' : 'Exceeding limit';
  String defaultThresholdLabel(int pct) => isPortuguese
      ? 'Limiar de aviso padrão: $pct%'
      : 'Default warning threshold: $pct%';

  String get displaySection => isPortuguese ? 'Apresentação' : 'Display';
  String get currencyLabel =>
      isPortuguese ? 'Moeda de apresentação' : 'Display currency';
  String get showPercentages =>
      isPortuguese ? 'Mostrar percentagens' : 'Show percentages';
  String get compactCategories =>
      isPortuguese ? 'Vista compacta das categorias' : 'Compact category view';

  // Privacy & Data screen
  String get privacyIntroTitle => isPortuguese
      ? 'Transparência e controlo total'
      : 'Transparency and full control';
  String get privacyIntroBody => isPortuguese
      ? 'Esta aplicação é uma ferramenta de organização pessoal de caráter informativo. Não existe integração bancária, tracking ou publicidade direcionada.'
      : 'This app is an informative personal organization tool. There is no banking integration, tracking, or targeted advertising.';
  String get privacyNoThirdPartyTitle => isPortuguese
      ? 'O que NÃO fazemos'
      : 'What we do NOT do';
  List<String> get privacyNoThirdPartyItems => isPortuguese
      ? const [
          'Não acedemos a contas bancárias nem pedimos credenciais bancárias.',
          'Não monitorizamos movimentos bancários nem tomamos decisões financeiras por ti.',
          'Não vendemos nem partilhamos os teus dados financeiros com terceiros.',
          'Não utilizamos serviços de analytics, tracking ou publicidade direcionada.',
        ]
      : const [
          'We do not access bank accounts or request banking credentials.',
          'We do not monitor bank transactions or make financial decisions for you.',
          'We do not sell or share your financial data with third parties.',
          'We do not use analytics, tracking, or targeted advertising services.',
        ];
  String get privacyServerUseTitle => isPortuguese
      ? 'Como os dados são usados pela aplicação'
      : 'How your data is used by the app';
  String get privacyServerUseBody => isPortuguese
      ? 'As informações que introduzes (perfil, pessoas do grupo, categorias, orçamentos, despesas e preferências) são enviadas para o backend da aplicação PrintMoney e guardadas na respetiva base de dados exclusivamente para manter os teus dados sincronizados, organizar o orçamento e calcular estatísticas. Estes dados não são partilhados com terceiros.'
      : 'The information you enter (profile, household people, categories, budgets, expenses, and preferences) is sent to the PrintMoney backend server and stored in its database exclusively to keep your data synchronized, organize your budget, and compute statistics. This data is never shared with third parties.';
  String get privacyRightsTitle => isPortuguese
      ? 'Os teus direitos sobre os dados'
      : 'Your data rights';
  String get privacyRightsBody => isPortuguese
      ? 'Podes consultar, editar e eliminar os teus registos em qualquer momento diretamente na aplicação.'
      : 'You can view, edit, and delete your records at any time directly inside the app.';
  String get deleteAllDataButton =>
      isPortuguese ? 'Eliminar todos os meus dados' : 'Delete all my data';
  String get confirmDeleteAllDataTitle => isPortuguese
      ? 'Eliminar todos os dados?'
      : 'Delete all your data?';
  String get confirmDeleteAllDataBody => isPortuguese
      ? 'Esta ação remove todas as despesas registadas, categorias personalizadas, pessoas adicionais e repõe o perfil e o orçamento. Não pode ser desfeita.'
      : 'This action removes all recorded expenses, custom categories, added people, and resets your profile and budget. This cannot be undone.';

  // FAQ screen (all 10 required questions)
  List<({String question, String answer})> get faqItems => isPortuguese
      ? const [
          (
            question: 'Qual é o objetivo desta aplicação?',
            answer:
                'A aplicação permite organizar o dinheiro e compreender como os gastos estão distribuídos pelas diferentes categorias.',
          ),
          (
            question: 'A aplicação controla os meus gastos?',
            answer:
                'Não. O utilizador introduz e organiza a sua própria informação. A aplicação apenas apresenta os dados de forma informativa.',
          ),
          (
            question: 'A aplicação tem acesso à minha conta bancária?',
            answer:
                'Não. Não existe integração bancária nem acesso às contas dos utilizadores.',
          ),
          (
            question: 'A aplicação partilha os meus dados?',
            answer:
                'Não existe partilha dos dados financeiros com terceiros para publicidade ou monitorização. Os dados introduzidos são processados e guardados apenas pelo backend da própria aplicação para garantir o seu funcionamento.',
          ),
          (
            question: 'Posso definir limites de gastos?',
            answer:
                'Sim. É possível estabelecer um orçamento geral e limites individuais para cada categoria.',
          ),
          (
            question: 'Posso receber notificações?',
            answer:
                'Sim. É possível configurar alertas informativos quando os limites definidos estão próximos de ser atingidos, são atingidos ou são ultrapassados.',
          ),
          (
            question: 'Posso utilizar a aplicação com várias pessoas?',
            answer:
                'Sim. É possível configurar o número de pessoas incluídas na organização do orçamento e associá-las às despesas.',
          ),
          (
            question: 'Como são calculadas as estatísticas?',
            answer:
                'As estatísticas são calculadas com base nas despesas efetivamente registadas pelo utilizador em comparação com os orçamentos definidos.',
          ),
          (
            question: 'Posso alterar o idioma e o tema?',
            answer:
                'Sim. Estas opções estão disponíveis em Perfil > Opções (Português/Inglês e tema Claro, Escuro ou Sistema).',
          ),
          (
            question: 'Posso eliminar os meus dados?',
            answer:
                'Sim. Podes editar ou eliminar qualquer despesa, categoria ou pessoa, ou eliminar todos os teus dados em Perfil > Privacidade e Dados.',
          ),
        ]
      : const [
          (
            question: 'What is the purpose of this application?',
            answer:
                'The application helps you organize your money and understand how expenses are distributed across categories.',
          ),
          (
            question: 'Does the application control my spending?',
            answer:
                'No. You enter and organize your own information. The application only presents your data in an informative way.',
          ),
          (
            question: 'Does the application have access to my bank account?',
            answer:
                'No. There is no banking integration or access to user bank accounts.',
          ),
          (
            question: 'Does the application share my data?',
            answer:
                'Financial data is never shared with third parties for advertising or tracking. Your data is processed and stored solely by the app backend to deliver its features.',
          ),
          (
            question: 'Can I set spending limits?',
            answer:
                'Yes. You can configure an overall budget and individual limits for each category.',
          ),
          (
            question: 'Can I receive notifications?',
            answer:
                'Yes. You can configure informative alerts when defined limits are approaching, reached, or exceeded.',
          ),
          (
            question: 'Can I use the application with multiple people?',
            answer:
                'Yes. You can configure the number of people included in your budget organization and optionally associate expenses with them.',
          ),
          (
            question: 'How are statistics calculated?',
            answer:
                'Statistics are calculated strictly from the expenses you actually register compared against your defined budgets.',
          ),
          (
            question: 'Can I change the language and theme?',
            answer:
                'Yes. Both options are available in Profile > Options (Portuguese/English and Light, Dark, or System theme).',
          ),
          (
            question: 'Can I delete my data?',
            answer:
                'Yes. You can edit or delete any expense, category, or person, or wipe all your data in Profile > Privacy & Data.',
          ),
        ];

  // Budget & Expenses screen
  String get budgetHeaderTitle =>
      isPortuguese ? 'Gestão financeira' : 'Financial management';
  String get budgetHeaderSubtitle => isPortuguese
      ? 'Organiza o teu orçamento e regista despesas'
      : 'Organize your budget and record expenses';
  String get generalBudget =>
      isPortuguese ? 'Orçamento geral' : 'Overall budget';
  String get editGeneralBudget =>
      isPortuguese ? 'Editar orçamento geral' : 'Edit overall budget';
  String get definedBudget =>
      isPortuguese ? 'Orçamento definido' : 'Defined budget';
  String get totalSpent => isPortuguese ? 'Gasto registado' : 'Recorded spent';
  String get remaining => isPortuguese ? 'Disponível' : 'Remaining';
  String get exceededBy => isPortuguese ? 'Excedido em' : 'Exceeded by';
  String get limitLabel => isPortuguese ? 'Limite' : 'Limit';
  String get noLimitSet =>
      isPortuguese ? 'Sem limite definido' : 'No limit set';
  String get addExpense =>
      isPortuguese ? 'Registar despesa' : 'Add expense';
  String get editExpense => isPortuguese ? 'Editar despesa' : 'Edit expense';
  String get addCategory => isPortuguese ? 'Nova categoria' : 'New category';
  String get editCategory =>
      isPortuguese ? 'Editar categoria' : 'Edit category';
  String get categoriesTitle => isPortuguese ? 'Categorias' : 'Categories';
  String get recentExpensesTitle =>
      isPortuguese ? 'Despesas registadas' : 'Recorded expenses';
  String get noExpensesYet => isPortuguese
      ? 'Ainda não existem despesas registadas. Toca em "Registar despesa" para começar.'
      : 'No expenses recorded yet. Tap "Add expense" to get started.';
  String get amountLabel => isPortuguese ? 'Valor' : 'Amount';
  String get categoryLabel => isPortuguese ? 'Categoria' : 'Category';
  String get dateLabel => isPortuguese ? 'Data' : 'Date';
  String get personOptionalLabel =>
      isPortuguese ? 'Pessoa associada (opcional)' : 'Associated person (optional)';
  String get notesOptionalLabel =>
      isPortuguese ? 'Observações (opcional)' : 'Notes (optional)';
  String get iconLabel => isPortuguese ? 'Ícone' : 'Icon';
  String get colorLabel => isPortuguese ? 'Cor' : 'Color';
  String get categoryNotifications => isPortuguese
      ? 'Notificações desta categoria'
      : 'Category notifications';
  String alertFromPercent(int pct) =>
      isPortuguese ? 'Aviso a partir de $pct%' : 'Alert from $pct%';
  String percentUsed(int pct) =>
      isPortuguese ? '$pct% usado' : '$pct% used';

  // Budget limit status labels
  String get statusApproaching =>
      isPortuguese ? 'Perto do limite' : 'Approaching limit';
  String get statusReached =>
      isPortuguese ? 'Limite atingido' : 'Limit reached';
  String get statusExceeded =>
      isPortuguese ? 'Limite ultrapassado' : 'Limit exceeded';
  String get alertExceededTitle =>
      isPortuguese ? 'Limite ultrapassado' : 'Limit exceeded';
  String get alertReachedTitle =>
      isPortuguese ? 'Limite atingido' : 'Limit reached';
  String get alertApproachingTitle =>
      isPortuguese ? 'Aproximação do limite' : 'Approaching limit';
  String get confirmDeleteExpenseTitle =>
      isPortuguese ? 'Eliminar despesa?' : 'Delete expense?';
  String confirmDeleteExpenseBody(String desc) => isPortuguese
      ? 'Tens a certeza que queres eliminar a despesa "$desc"?'
      : 'Are you sure you want to delete the expense "$desc"?';
  String get confirmDeleteCategoryTitle =>
      isPortuguese ? 'Eliminar categoria?' : 'Delete category?';
  String confirmDeleteCategoryBody(String name) => isPortuguese
      ? 'Eliminar "$name" também remove as despesas associadas a esta categoria.'
      : 'Deleting "$name" will also remove expenses associated with this category.';

  // Default category localization by slug
  String localizedCategoryName(String? slug, String fallback) {
    if (slug == null || isPortuguese) {
      return fallback;
    }
    return switch (slug) {
      'food' => 'Food',
      'housing' => 'Housing',
      'transport' => 'Transport',
      'health' => 'Health',
      'education' => 'Education',
      'leisure' => 'Leisure',
      'shopping' => 'Shopping',
      'subscriptions' => 'Subscriptions',
      'savings' => 'Savings',
      'other' => 'Other',
      _ => fallback,
    };
  }

  // Statistics screen
  String get statsTitle => isPortuguese ? 'Estatísticas' : 'Statistics';
  String get statsSubtitle => isPortuguese
      ? 'Baseadas nas despesas efetivamente registadas'
      : 'Calculated from your actually recorded expenses';
  String get financialSummary =>
      isPortuguese ? 'Resumo financeiro' : 'Financial summary';
  String get totalExpensesLabel =>
      isPortuguese ? 'Total de despesas' : 'Total expenses';
  String get recordedCountLabel =>
      isPortuguese ? 'Registos' : 'Records';
  String get categoryDistribution =>
      isPortuguese ? 'Distribuição por categoria' : 'Spending by category';
  String get budgetVsActual =>
      isPortuguese ? 'Orçamento vs. Despesas reais' : 'Budget vs. Actual spending';
  String get monthlyEvolution =>
      isPortuguese ? 'Evolução mensal' : 'Monthly evolution';
  String get expenseHistory =>
      isPortuguese ? 'Histórico de despesas' : 'Expense history';
  String get noStatsDataYet => isPortuguese
      ? 'Regista despesas na secção Orçamento para visualizar gráficos e distribuições reais.'
      : 'Record expenses in the Budget tab to see real charts and breakdowns.';

  // Advanced monthly statistics insights
  String get monthlyInsightsTitle =>
      isPortuguese ? 'Indicadores do mês' : 'Monthly insights';
  String get monthlyIncomeLabel =>
      isPortuguese ? 'Rendimento mensal' : 'Monthly income';
  String get editMonthlyIncomeTitle =>
      isPortuguese ? 'Definir rendimento mensal' : 'Set monthly income';
  String get editMonthlyIncomeHint => isPortuguese
      ? 'Usado para calcular a tua taxa de poupança mensal.'
      : 'Used to calculate your monthly savings rate.';
  String get savingsRateTitle =>
      isPortuguese ? 'Taxa de poupança' : 'Savings rate';
  String get savingsRateHintUnconfigured => isPortuguese
      ? 'Define o teu rendimento mensal ou orçamento para calcular.'
      : 'Set your monthly income or budget to calculate.';
  String savingsRateIncomeDetail(String savedFormatted, bool isPositive) =>
      isPortuguese
      ? (isPositive
            ? 'Poupança estimada de $savedFormatted do rendimento'
            : 'Acima do rendimento em $savedFormatted')
      : (isPositive
            ? 'Estimated savings of $savedFormatted of income'
            : 'Over income by $savedFormatted');
  String savingsRateBudgetFallbackDetail(
    String savedFormatted,
    bool isPositive,
  ) => isPortuguese
      ? (isPositive
            ? '$savedFormatted do orçamento · Toca para definir rendimento'
            : 'Acima do orçamento em $savedFormatted · Definir rendimento')
      : (isPositive
            ? '$savedFormatted of budget · Tap to set income'
            : 'Over budget by $savedFormatted · Set income');

  String get dailyAverageTitle =>
      isPortuguese ? 'Média diária de gastos' : 'Daily spending average';
  String get perDaySuffix => isPortuguese ? '/ dia' : '/ day';
  String dailyAverageSubtitle(int daysElapsed, String monthTotalFormatted) =>
      isPortuguese
      ? 'Média em $daysElapsed ${daysElapsed == 1 ? 'dia' : 'dias'} ($monthTotalFormatted este mês)'
      : 'Average across $daysElapsed ${daysElapsed == 1 ? 'day' : 'days'} ($monthTotalFormatted this month)';

  String get monthlyForecastTitle =>
      isPortuguese ? 'Previsão mensal' : 'Monthly forecast';
  String monthlyForecastPace(int daysInMonth) => isPortuguese
      ? 'Estimativa para $daysInMonth dias ao ritmo atual'
      : 'Estimate for $daysInMonth days at current pace';
  String monthlyForecastOnTrack(String underFormatted) => isPortuguese
      ? 'Dentro do limite (margem de $underFormatted)'
      : 'On track ($underFormatted under limit)';
  String monthlyForecastOver(String overFormatted) => isPortuguese
      ? 'Previsto exceder o limite em $overFormatted'
      : 'Projected to exceed limit by $overFormatted';

  String get topGrowingCategoryTitle => isPortuguese
      ? 'Categoria com maior crescimento'
      : 'Fastest-growing category';
  String get topGrowingCategoryEmpty => isPortuguese
      ? 'Sem aumento de gastos face ao mês anterior.'
      : 'No spending increase compared to last month.';
  String get newThisMonthBadge =>
      isPortuguese ? 'Novo este mês' : 'New this month';
  String topGrowingComparison(String currentFormatted, String prevFormatted) =>
      isPortuguese
      ? '$currentFormatted este mês vs. $prevFormatted no mês anterior'
      : '$currentFormatted this month vs. $prevFormatted last month';

  // Interactive first-launch cloud tutorial
  String get tutorialMenuTitle =>
      isPortuguese ? 'Tutorial da aplicação' : 'App tutorial';
  String get tutorialMenuSubtitle => isPortuguese
      ? 'Rever o guia interativo sobre cada secção da app'
      : 'Replay the interactive guide for each section of the app';
  String get tutorialSkip => isPortuguese ? 'Saltar' : 'Skip';
  String get tutorialBack => isPortuguese ? 'Anterior' : 'Back';
  String get tutorialNext => isPortuguese ? 'Seguinte' : 'Next';
  String get tutorialFinish => isPortuguese ? 'Começar' : 'Get started';
  String tutorialStepBadge(int current, int total) => isPortuguese
      ? 'Passo $current de $total'
      : 'Step $current of $total';

  String get tutorialWelcomeTitle =>
      isPortuguese ? 'Bem-vindo ao PrintMoney!' : 'Welcome to PrintMoney!';
  String get tutorialWelcomeBody => isPortuguese
      ? 'Este guia rápido mostra-te o que cada parte da aplicação faz para organizares o teu dinheiro com clareza. Podes mudar o idioma (PT/EN) aqui em cima.'
      : 'This quick tour shows what each part of the app does so you can organize your money clearly. You can switch the language (PT/EN) right above.';

  String get tutorialBudgetSummaryTitle =>
      isPortuguese ? 'Resumo do orçamento geral' : 'Overall budget summary';
  String get tutorialBudgetSummaryBody => isPortuguese
      ? 'Vê num só olhar o orçamento definido, o total já gasto e o valor disponível. Toca no ícone de editar para ajustar o teu limite geral.'
      : 'See your defined budget, total recorded spending, and remaining balance at a glance. Tap the edit icon to adjust your overall limit.';

  String get tutorialBudgetActionsTitle => isPortuguese
      ? 'Registar despesas e categorias'
      : 'Record expenses & categories';
  String get tutorialBudgetActionsBody => isPortuguese
      ? 'Toca em "Registar despesa" para anotar cada gasto manualmente, ou em "Nova categoria" para criar categorias personalizadas com os teus limites.'
      : 'Tap "Add expense" to log each expense manually, or "New category" to create custom categories with your own spending limits.';

  String get tutorialCategoriesTitle =>
      isPortuguese ? 'Categorias e alertas' : 'Categories & limit alerts';
  String get tutorialCategoriesBody => isPortuguese
      ? 'Cada categoria mostra o progresso dos teus gastos. Toca num cartão para editar o limite ou no sino para ativar alertas antes de ultrapassar o valor.'
      : 'Each category tracks your spending progress. Tap a card to edit its limit or tap the bell icon to toggle alerts before you exceed your limit.';

  String get tutorialStatisticsTitle =>
      isPortuguese ? 'Estatísticas reais' : 'Real statistics';
  String get tutorialStatisticsBody => isPortuguese
      ? 'Aqui acompanhas o resumo financeiro, a distribuição por categoria, a comparação entre orçamento e gastos reais e a evolução ao longo dos meses.'
      : 'Here you can track your financial summary, category breakdown, budget vs. actual spending comparison, and monthly evolution.';

  String get tutorialProfileTitle => isPortuguese
      ? 'Perfil, grupo e opções'
      : 'Profile, household & options';
  String get tutorialProfileBody => isPortuguese
      ? 'Edita o teu perfil, gere as pessoas do agregado familiar e acede a Opções (idioma, tema claro/escuro, moeda e notificações), Privacidade e FAQ.'
      : 'Edit your profile, manage household members, and access Options (language, light/dark theme, currency, and notifications), Privacy, and FAQ.';

  String get tutorialNavigationTitle =>
      isPortuguese ? 'Barra de navegação' : 'Navigation bar';
  String get tutorialNavigationBody => isPortuguese
      ? 'Alterna a qualquer momento entre Perfil, Orçamento e Estatísticas aqui em baixo. Podes voltar a ver este tutorial sempre que quiseres em Perfil.'
      : 'Switch anytime between Profile, Budget, and Statistics down here. You can replay this tutorial whenever you like from the Profile tab.';
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (supported) => supported.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}
