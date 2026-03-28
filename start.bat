@echo off
title TODO Project - Iniciando servicios...

echo ============================================
echo   TODO Project - Sistema de Gestion de Tareas
echo ============================================
echo.

:: -----------------------------------------------
:: 1. Verificaciones previas
:: -----------------------------------------------

where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Python no esta instalado o no esta en el PATH.
    echo Descargalo desde https://www.python.org/downloads/
    pause
    exit /b 1
)

where node >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js no esta instalado o no esta en el PATH.
    echo Descargalo desde https://nodejs.org/
    pause
    exit /b 1
)

where ng >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Angular CLI no encontrado. Instalando globalmente...
    call npm install -g @angular/cli
    echo.
)

:: -----------------------------------------------
:: 2. Crear entorno virtual si no existe
:: -----------------------------------------------

if not exist ".venv\Scripts\activate.bat" (
    echo [INFO] Creando entorno virtual .venv ...
    python -m venv .venv
    echo.
)

:: -----------------------------------------------
:: 3. Instalar dependencias de Python
:: -----------------------------------------------

echo [INFO] Instalando dependencias de Python...
call .venv\Scripts\activate.bat
pip install -r requirements.txt --quiet
echo.

:: -----------------------------------------------
:: 4. Instalar dependencias de Node.js
:: -----------------------------------------------

if not exist "todo_frontend\node_modules" (
    echo [INFO] Instalando dependencias del frontend...
    cd todo_frontend
    call npm install
    cd ..
    echo.
) else (
    echo [OK] Dependencias del frontend ya instaladas.
    echo.
)

:: -----------------------------------------------
:: 5. Aplicar migraciones de Django
:: -----------------------------------------------

echo [INFO] Aplicando migraciones de la base de datos...
cd todo_backend
python manage.py makemigrations --noinput
python manage.py migrate --run-syncdb
cd ..
echo.

:: -----------------------------------------------
:: 6. Iniciar servicios
:: -----------------------------------------------

echo [OK] Iniciando backend en http://localhost:8000 ...
start "TODO Backend - Django" cmd /k "cd /d %~dp0 && .venv\Scripts\activate.bat && cd todo_backend && python manage.py runserver"

timeout /t 3 /nobreak >nul

echo [OK] Iniciando frontend en http://localhost:4200 ...
start "TODO Frontend - Angular" cmd /k "cd /d %~dp0todo_frontend && ng serve"

echo.
echo ============================================
echo   Backend:  http://localhost:8000
echo   Frontend: http://localhost:4200
echo   Admin:    http://localhost:8000/admin
echo ============================================
echo.
echo Se abrieron dos ventanas de terminal.
echo Cierra ambas ventanas para detener los servicios.
echo.
pause
