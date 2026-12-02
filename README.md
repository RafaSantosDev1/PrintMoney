# PrintMoney

Aplicação Full Stack de gestão financeira pessoal de caráter informativo e organizacional, desenvolvida com **Flutter** (Frontend) e **Node.js + TypeScript + Express + Prisma + SQLite** (Backend, preparada para migrar futuramente para PostgreSQL).

## Estrutura do Projeto

```text
PrintMoney/
├── frontend/
│   └── mobile/              # Aplicação Flutter (Material Design 3, i18n PT/EN, Claro/Escuro/Sistema)
├── backend/                 # API REST em Node.js + TypeScript + Express + Prisma (SQLite)
│   ├── prisma/schema.prisma # Modelos: User, Profile, Person, Budget, Category, Expense, Preferences
│   ├── src/
│   └── tests/
└── docs/
    ├── architecture/
    └── api/
```

## 1. Iniciar o Backend (Node.js + Prisma + SQLite)

```powershell
cd backend
Copy-Item .env.example .env   # apenas na primeira vez (se .env ainda não existir)
npm install
npm run prisma:generate
npm run prisma:push
npm run dev
```

A API fica disponível em `http://localhost:3000/api` (teste rápido: `GET http://localhost:3000/api/health`).

### Testes e verificação do Backend

```powershell
cd backend
npm run typecheck
npm run build
npm test
```

## 2. Executar o Frontend (Flutter)

> **Nota no Windows:** Como a app usa o plugin `shared_preferences` para persistir tema e idioma localmente, ativa o **Modo de Programador do Windows** (`start ms-settings:developers`) caso o Flutter peça suporte para symlinks.

```powershell
cd frontend/mobile
flutter pub get

# Correr no Chrome (Web) ligado ao backend local
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api

# Correr em emulador Android (10.0.2.2 aponta para o localhost do PC)
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

### Testes do Frontend

```powershell
cd frontend/mobile
flutter analyze
flutter test
```

## 3. Gerar APK Android (Produção)

Nunca utilizes `localhost` no APK de produção — passa sempre um URL HTTPS público:

```powershell
cd frontend/mobile
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.teudominio.com/api
```
