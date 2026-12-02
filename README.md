# PrintMoney

A project to help people manage their money and understand where they spend, as well as where they earn money or assets of value.

## Estrutura do Projeto

```text
PrintMoney/
├── frontend/
│   └── mobile/        
├── backend/           
└── docs/
    ├── architecture/  
    └── api/           
```

## Executar o Backend

```powershell
cd backend
Copy-Item .env.example .env
npm install
npm run dev
```

A API fica disponível em `http://localhost:3000/api/v1/health`.

### Testes do Backend

```powershell
cd backend
npm test
npm run test:unit
npm run test:api
npm run test:integration
```

## Executar o Frontend (Flutter)

```powershell
cd frontend/mobile
flutter pub get

# Web (Chrome)
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/api/v1

# Emulador Android (10.0.2.2 aponta para o localhost da máquina anfitriã)
flutter run -d android --dart-define=API_BASE_URL=http://10.0.2.2:3000/api/v1
```

### Testes do Frontend

```powershell
cd frontend/mobile
flutter analyze
flutter test
# Testes de integração (requer dispositivo/emulador ou Chrome):
flutter test integration_test/app_test.dart
```

## Gerar APK Android (Produção)

> **Importante:** Nunca uses `localhost` no APK de produção. Define sempre o URL público HTTPS da API via `--dart-define`.

```powershell
cd frontend/mobile
flutter build apk --release --dart-define=APP_ENV=production --dart-define=API_BASE_URL=https://api.teudominio.com/api/v1
```

O ficheiro gerado fica em `frontend/mobile/build/app/outputs/flutter-apk/app-release.apk`.
