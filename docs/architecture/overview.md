# Arquitetura — PrintMoney Full Stack

## Visão geral

O projeto está dividido em dois projetos independentes dentro do mesmo repositório:

- **`frontend/mobile/`** — Aplicação Flutter (Material Design 3) que comunica exclusivamente com o Backend via API REST (JSON). Nunca acede diretamente à base de dados.
- **`backend/`** — API REST em Node.js + TypeScript + Express.js, com validação no servidor (Zod), tratamento centralizado de erros e camada de persistência desacoplada preparada para PostgreSQL.

## Fluxo de dados

```text
Flutter UI (features/*/screens & widgets)
   │
   ▼
Controller (features/*/controllers)
   │
   ▼
Repository (data/repositories) ──► Service (data/services) ──► ApiClient (core/network)
                                                                     │ HTTP / JSON
                                                                     ▼
Express Router (backend/src/routes)
   │  middlewares (helmet, cors, auth, validateRequest)
   ▼
Controller (backend/src/controllers)
   │
   ▼
Service (backend/src/services)  ◄── lógica de negócio
   │
   ▼
Repository (backend/src/repositories) ──► DatabaseClient (backend/src/config/database.ts)
                                              │
                                              ▼
                                 In-Memory (atual) / PostgreSQL (futuro)
```

## Como integrar PostgreSQL futuramente

1. Instalar `pg` e `@types/pg` em `backend/`.
2. Implementar `PostgresDatabaseClient` a partir da interface `DatabaseClient` em `backend/src/config/database.ts`.
3. Configurar `DATABASE_URL` no ficheiro `backend/.env` (nunca no código nem no Flutter).
4. Atualizar a factory `createDatabaseClient` para instanciar `PostgresDatabaseClient`.
5. Criar repositórios SQL por funcionalidade em `backend/src/repositories/` mantendo os `services/` inalterados.
