# Convenções e Endpoints da API REST — PrintMoney

## Prefixo base

Todos os endpoints estão disponíveis em `/api` (e também com alias `/api/v1` para compatibilidade).

## Formato das respostas JSON

### Sucesso

```json
{
  "success": true,
  "data": { ... }
}
```

### Erro

```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Validation failed.",
    "details": [
      { "path": "amount", "message": "Amount must be greater than zero" }
    ]
  }
}
```

## Endpoints disponíveis

### Saúde / Diagnóstico
- `GET /api/health` — estado da API e ligação Prisma/SQLite.
- `POST /api/health/echo` — eco validado com Zod.

### Perfil e Dados
- `GET /api/profile` — devolve o perfil e o número de pessoas no grupo.
- `PUT /api/profile` — atualiza nome, descrição e dia de início do ciclo mensal.
- `DELETE /api/profile/data` — elimina todos os dados associados ao utilizador e reinicia a conta limpa.

### Pessoas
- `GET /api/persons` — lista pessoas incluídas na gestão.
- `POST /api/persons` — adiciona uma pessoa (`name`, `role`).
- `PUT /api/persons/:id` — atualiza uma pessoa.
- `DELETE /api/persons/:id` — remove uma pessoa (protege a última pessoa restante).

### Categorias
- `GET /api/categories` — lista categorias com métricas reais calculadas a partir das despesas (`spentAmount`, `remainingAmount`, `usagePercent`, `limitStatus`).
- `POST /api/categories` — cria uma nova categoria com nome, ícone, cor, limite e alertas.
- `PUT /api/categories/:id` — atualiza nome, limite, limiar de aviso, cor, ícone ou estado das notificações.
- `DELETE /api/categories/:id` — elimina uma categoria.

### Orçamentos
- `GET /api/budgets` — lista os orçamentos definidos.
- `POST /api/budgets` — cria um orçamento (`name`, `month`, `totalLimit`, `notes`).
- `PUT /api/budgets/:id` — atualiza o orçamento definido.

### Despesas
- `GET /api/expenses` — lista despesas registadas (suporta filtros `?categoryId=`, `?personId=`, `?month=YYYY-MM`).
- `POST /api/expenses` — regista manualmente uma despesa (`description`, `amount`, `categoryId`, `date`, `personId?`, `notes?`).
- `PUT /api/expenses/:id` — edita uma despesa existente.
- `DELETE /api/expenses/:id` — elimina uma despesa.

### Preferências
- `GET /api/preferences` — devolve idioma (`pt`/`en`), tema (`light`/`dark`/`system`), moeda, opções visuais e preferências de notificações.
- `PUT /api/preferences` — atualiza preferências de utilizador e notificações.

### Estatísticas (calculadas a partir das despesas registadas)
- `GET /api/statistics/summary` — resumo financeiro global (total de despesas, orçamento efetivo, saldo restante, contagem de registos).
- `GET /api/statistics/categories` — distribuição de gastos e comparação orçamento vs. despesa real por categoria.
- `GET /api/statistics/monthly` — evolução mensal dos gastos agregada por `YYYY-MM`.
