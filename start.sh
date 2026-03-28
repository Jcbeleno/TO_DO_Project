#!/bin/bash

echo "============================================"
echo "  TODO Project - Sistema de Gestión de Tareas"
echo "============================================"
echo ""

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

# -----------------------------------------------
# 1. Verificaciones previas
# -----------------------------------------------

if ! command -v python3 &> /dev/null; then
    echo -e "${RED}[ERROR]${NC} Python3 no está instalado."
    echo "Instálalo desde https://www.python.org/downloads/"
    exit 1
fi

if ! command -v node &> /dev/null; then
    echo -e "${RED}[ERROR]${NC} Node.js no está instalado."
    echo "Instálalo desde https://nodejs.org/"
    exit 1
fi

if ! command -v ng &> /dev/null; then
    echo -e "${YELLOW}[INFO]${NC} Angular CLI no encontrado. Instalando globalmente..."
    npm install -g @angular/cli
    echo ""
fi

# -----------------------------------------------
# 2. Crear entorno virtual si no existe
# -----------------------------------------------

if [ ! -d ".venv" ]; then
    echo -e "${YELLOW}[INFO]${NC} Creando entorno virtual .venv ..."
    python3 -m venv .venv
    echo ""
fi

# -----------------------------------------------
# 3. Instalar dependencias de Python
# -----------------------------------------------

echo -e "${YELLOW}[INFO]${NC} Instalando dependencias de Python..."
source .venv/bin/activate
pip install -r requirements.txt --quiet
echo ""

# -----------------------------------------------
# 4. Instalar dependencias de Node.js
# -----------------------------------------------

if [ ! -d "todo_frontend/node_modules" ]; then
    echo -e "${YELLOW}[INFO]${NC} Instalando dependencias del frontend (npm install)..."
    cd todo_frontend && npm install && cd ..
    echo ""
else
    echo -e "${GREEN}[OK]${NC} Dependencias del frontend ya instaladas."
    echo ""
fi

# -----------------------------------------------
# 5. Aplicar migraciones de Django
# -----------------------------------------------

echo -e "${YELLOW}[INFO]${NC} Aplicando migraciones de la base de datos..."
cd todo_backend
python manage.py makemigrations --noinput
python manage.py migrate --run-syncdb
cd ..
echo ""

# -----------------------------------------------
# 6. Iniciar servicios
# -----------------------------------------------

cleanup() {
    echo ""
    echo -e "${YELLOW}[INFO]${NC} Deteniendo servicios..."
    kill $BACKEND_PID 2>/dev/null
    kill $FRONTEND_PID 2>/dev/null
    exit 0
}

trap cleanup SIGINT SIGTERM

echo -e "${GREEN}[OK]${NC} Iniciando backend en http://localhost:8000 ..."
cd todo_backend
python manage.py runserver &
BACKEND_PID=$!
cd ..

sleep 2

echo -e "${GREEN}[OK]${NC} Iniciando frontend en http://localhost:4200 ..."
cd todo_frontend
npx ng serve &
FRONTEND_PID=$!
cd ..

echo ""
echo "============================================"
echo "  Backend:  http://localhost:8000"
echo "  Frontend: http://localhost:4200"
echo "  Admin:    http://localhost:8000/admin"
echo "============================================"
echo ""
echo "Presiona Ctrl+C para detener ambos servicios."
echo ""

wait $BACKEND_PID $FRONTEND_PID
