# TODO Project — Sistema de Gestión de Tareas

Aplicación Full Stack de gestión de tareas (TODO list) con **Django REST Framework** en el backend y **Angular 17** en el frontend.

---

## Requisitos previos

| Herramienta | Versión mínima | Verificar con            | Descargar desde                        |
|-------------|----------------|--------------------------|----------------------------------------|
| Python      | 3.10+          | `python --version`       | https://www.python.org/downloads/      |
| Node.js     | 18+            | `node --version`         | https://nodejs.org/                    |
| npm         | 9+             | `npm --version`          | (incluido con Node.js)                 |
| Angular CLI | 17+            | `ng version`             | `npm install -g @angular/cli`          |

---

## Estructura del proyecto

```
TODO_PROJECT/
├── requirements.txt        # Dependencias de Python (usado por los scripts)
├── start.bat               # Script de inicio automático (Windows)
├── start.sh                # Script de inicio automático (Linux/macOS)
├── README.md               # Este archivo
├── .venv/                  # Entorno virtual de Python
├── todo_backend/           # Backend — Django REST Framework
│   ├── manage.py
│   ├── requirements.txt
│   ├── db.sqlite3
│   ├── todo_project/
│   │   ├── settings.py     # Configuración global (CORS, DRF, DB)
│   │   ├── urls.py         # Rutas raíz (/admin, /api)
│   │   └── wsgi.py
│   └── tasks/
│       ├── models.py       # Modelo Task (título, descripción, completado, fechas)
│       ├── serializers.py  # Conversión modelo ↔ JSON
│       ├── views.py        # Lógica de cada endpoint (APIView)
│       ├── urls.py         # Rutas de la API (/api/tasks/)
│       └── admin.py        # Registro en panel admin
└── todo_frontend/          # Frontend — Angular 17
    ├── package.json        # Dependencias de Node.js
    ├── angular.json
    └── src/
        ├── main.ts                            # Bootstrap de la app
        ├── styles.css                         # Estilos globales (CSS variables)
        └── app/
            ├── app.component.ts               # Componente raíz
            ├── models/task.model.ts            # Interfaces TypeScript
            ├── services/task.service.ts        # Servicio HTTP (llamadas a la API)
            └── components/task-list/
                ├── task-list.component.ts      # Lógica CRUD + Reactive Forms
                ├── task-list.component.html    # Template (formulario, lista, modal)
                └── task-list.component.css     # Estilos del componente
```

---

## Opción 1 — Ejecución con script (recomendado)

El script se encarga de todo: crea el entorno virtual si no existe, instala las dependencias de Python y Node.js, aplica las migraciones de la base de datos, y levanta ambos servidores.

### Windows

```bash
start.bat
```

O doble clic sobre el archivo `start.bat`.

Se abrirán **dos ventanas de terminal** (una para el backend, otra para el frontend). Para detener los servicios, cierra ambas ventanas.

### Linux / macOS

```bash
chmod +x start.sh
./start.sh
```

Ambos servicios corren en la misma terminal. Para detenerlos, presiona `Ctrl+C`.

---

## Opción 2 — Ejecución manual

Se necesitan **dos terminales** abiertas simultáneamente.

### Terminal 1 — Backend (Django)

```bash
# Situarse en la raíz del proyecto
cd TODO_PROJECT

# Crear entorno virtual (solo la primera vez)
python -m venv .venv

# Activar entorno virtual
# Windows:
.venv\Scripts\activate
# Linux/macOS:
source .venv/bin/activate

# Instalar dependencias de Python (solo la primera vez o si cambian)
pip install -r requirements.txt

# Ir al directorio del backend
cd todo_backend

# Crear archivos de migración y aplicar migraciones (solo la primera vez o si cambia el modelo)
python manage.py makemigrations
python manage.py migrate

# (Opcional) Crear superusuario para acceder al panel admin
python manage.py createsuperuser

# Iniciar el servidor de desarrollo
python manage.py runserver
```

El backend queda corriendo en **http://localhost:8000**.

### Terminal 2 — Frontend (Angular)

```bash
# Ir al directorio del frontend
cd TODO_PROJECT/todo_frontend

# Instalar dependencias de Node.js (solo la primera vez o si cambian)
npm install

# Iniciar el servidor de desarrollo de Angular
ng serve
```

El frontend queda corriendo en **http://localhost:4200**.

### Verificar que todo funciona

1. Abrir **http://localhost:4200** en el navegador — debe aparecer la interfaz de tareas.
2. Abrir **http://localhost:8000/api/tasks/** en el navegador — debe responder con `[]` (lista vacía en JSON).
3. Crear una tarea desde la interfaz y verificar que aparece en la lista.

---

## Endpoints de la API

| Método | URL                  | Descripción               | Body (JSON)                                                    |
|--------|----------------------|---------------------------|----------------------------------------------------------------|
| GET    | `/api/tasks/`        | Listar todas las tareas   | —                                                              |
| POST   | `/api/tasks/`        | Crear una nueva tarea     | `{"title": "...", "description": "..."}`                       |
| GET    | `/api/tasks/{id}/`   | Obtener tarea específica  | —                                                              |
| PUT    | `/api/tasks/{id}/`   | Actualizar tarea completa | `{"title": "...", "description": "...", "completed": true}`    |
| DELETE | `/api/tasks/{id}/`   | Eliminar tarea            | —                                                              |

### Ejemplo con curl

```bash
# Crear tarea
curl -X POST http://localhost:8000/api/tasks/ -H "Content-Type: application/json" -d "{\"title\": \"Estudiar Angular\", \"description\": \"Completar el tutorial\"}"

# Listar tareas
curl http://localhost:8000/api/tasks/

# Marcar como completada
curl -X PUT http://localhost:8000/api/tasks/1/ -H "Content-Type: application/json" -d "{\"title\": \"Estudiar Angular\", \"description\": \"Completar el tutorial\", \"completed\": true}"

# Eliminar tarea
curl -X DELETE http://localhost:8000/api/tasks/1/
```

---

## Modelo de datos

```
Task
├── id           int          PK, auto-generado
├── title        string       Requerido, máx. 200 caracteres
├── description  string       Opcional, default ""
├── completed    boolean      Default false
├── created_at   datetime     Auto-asignado al crear
└── updated_at   datetime     Auto-actualizado al guardar
```

---

## Puertos

| Servicio       | Puerto | URL                          |
|----------------|--------|------------------------------|
| Backend (API)  | 8000   | http://localhost:8000        |
| Frontend (UI)  | 4200   | http://localhost:4200        |
| Admin (Django) | 8000   | http://localhost:8000/admin  |

---

## Tecnologías utilizadas

**Backend:**
- Python 3.10+
- Django 5.1.4
- Django REST Framework 3.15.2
- django-cors-headers 4.6.0
- SQLite3

**Frontend:**
- Angular 17
- TypeScript 5.4
- RxJS 7.8
- Reactive Forms
