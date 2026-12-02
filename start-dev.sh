#!/usr/bin/env bash
set -euo pipefail

# PrintMoney — Script para iniciar Backend (Node.js) + Frontend (Flutter)
# Uso:
#   ./start-dev.sh            (abre no Chrome por defeito)
#   ./start-dev.sh android    (abre no emulador Android com 10.0.2.2)
#   ./start-dev.sh windows    (abre como app desktop Windows)

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$ROOT_DIR/backend"
FRONTEND_DIR="$ROOT_DIR/frontend/mobile"
DEVICE="${1:-chrome}"

if [[ "$DEVICE" == "android" ]]; then
  API_BASE_URL="${API_BASE_URL:-http://10.0.2.2:3000/api}"
else
  API_BASE_URL="${API_BASE_URL:-http://localhost:3000/api}"
fi

BACKEND_PID=""

cleanup() {
  if [[ -n "$BACKEND_PID" ]] && kill -0 "$BACKEND_PID" 2>/dev/null; then
    echo ""
    echo "[PrintMoney] A parar o backend (PID $BACKEND_PID)..."
    kill "$BACKEND_PID" 2>/dev/null || true
    wait "$BACKEND_PID" 2>/dev/null || true
  fi
}

trap cleanup EXIT INT TERM

# 1. Preparar backend se necessário
if [[ ! -f "$BACKEND_DIR/.env" && -f "$BACKEND_DIR/.env.example" ]]; then
  echo "[PrintMoney] A criar backend/.env a partir de .env.example..."
  cp "$BACKEND_DIR/.env.example" "$BACKEND_DIR/.env"
fi

if [[ ! -d "$BACKEND_DIR/node_modules" ]]; then
  echo "[PrintMoney] A instalar dependências do backend..."
  (cd "$BACKEND_DIR" && npm install)
fi

if [[ ! -f "$BACKEND_DIR/prisma/dev.db" ]]; then
  echo "[PrintMoney] A preparar base de dados SQLite (Prisma)..."
  (cd "$BACKEND_DIR" && npm run prisma:generate && npm run prisma:push)
fi

# 2. Iniciar backend em segundo plano
echo "[PrintMoney] A iniciar backend em http://localhost:3000/api ..."
(cd "$BACKEND_DIR" && npm run dev) &
BACKEND_PID=$!

# Esperar que o backend fique pronto (até 25s)
echo "[PrintMoney] A aguardar resposta do backend..."
READY=0
for _ in $(seq 1 25); do
  if curl -fsS "http://localhost:3000/api/health" >/dev/null 2>&1; then
    READY=1
    break
  fi
  if ! kill -0 "$BACKEND_PID" 2>/dev/null; then
    echo "[PrintMoney] Erro: o backend terminou inesperadamente."
    exit 1
  fi
  sleep 1
done

if [[ "$READY" -eq 1 ]]; then
  echo "[PrintMoney] Backend pronto!"
else
  echo "[PrintMoney] Aviso: backend ainda está a arrancar; a continuar com o frontend..."
fi

# 3. Iniciar frontend Flutter
echo "[PrintMoney] A iniciar Flutter em '$DEVICE' (API_BASE_URL=$API_BASE_URL)..."
cd "$FRONTEND_DIR"
flutter run -d "$DEVICE" --dart-define="API_BASE_URL=$API_BASE_URL"
