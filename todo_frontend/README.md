# TODO Frontend — Angular

## Requisitos previos

- Node.js 18+
- Angular CLI (`npm install -g @angular/cli`)

## Instalación y ejecución

```bash
# 1. Instalar dependencias
npm install

# 2. Ejecutar servidor de desarrollo
ng serve
```

El frontend corre en **http://localhost:4200**.

## Notas

- El backend Django debe estar corriendo en `http://localhost:8000` para que las llamadas HTTP funcionen.
- Se utilizan **Reactive Forms** para los formularios.
- Se utiliza un **servicio** (`TaskService`) para encapsular todas las llamadas HTTP.
- La interfaz incluye: crear tareas, listarlas, marcar como completadas, editar (modal) y eliminar.
