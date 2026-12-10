# TaskFlow

## TaskFlow
* **Problema:** Necesidad de organizar actividades académicas semanales, registrar pendientes por prioridad y filtrar rápidamente qué tareas faltan por entregar.
* **Usuario objetivo:** Estudiante que planifica entregas académicas semanales desde su teléfono móvil.

### Historias de usuario y criterios de aceptación
1. **Listar tareas:** Como estudiante, quiero listar mis tareas para ver qué debo hacer. *(Criterio: la lista muestra título, prioridad y estado de cada tarea).*
2. **Consultar detalle:** Como estudiante, quiero abrir una tarea para leer su descripción. *(Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida).*
3. **Crear tarea:** Como estudiante, quiero crear una tarea para registrar un pendiente. *(Criterio: el formulario guarda una tarea válida y la lista la muestra).*
4. **Editar tarea:** Como estudiante, quiero editar una tarea para corregir sus datos. *(Criterio: los cambios guardados aparecen en lista y detalle).*
5. **Eliminar tarea:** Como estudiante, quiero eliminar una tarea terminada para limpiar la lista. *(Criterio: después de confirmar, la tarea desaparece de la lista).*

### Modelo de datos
* **`Task`** (`lib/features/tasks/domain/task.dart`): `id` (entero único), `title` (texto), `description` (texto), `priority` (`Alta`, `Media` o `Baja`), `isCompleted` (booleano) y `userId` (entero del usuario de prueba).

---

## Requisitos
* **Flutter SDK** (`>= 3.11.0`) y **Dart SDK** incluidos en el entorno.
* **Android SDK** configurado (Android Studio o herramientas de línea de comandos).
* **Dispositivo de ejecución:** Un emulador Android, simulador iOS o teléfono físico con depuración USB activada.
* **Conexión a internet:** Necesaria para consultar la API pública de tareas.

---

## Instalación
1. Clonar el repositorio y entrar a la carpeta raíz del proyecto:
   ```bash
   git clone [https://github.com/madeluki2/taskflow.git](https://github.com/madeluki2/taskflow.git)
   cd taskflow
   ```
2. Descargar las dependencias declaradas en `pubspec.yaml`:
   ```bash
   flutter pub get
   ```
3. Ejecutar la aplicación en el emulador o dispositivo conectado:
   ```bash
   flutter run
   ```

---

## Arquitectura
TaskFlow sigue una arquitectura **MVVM (Model - View - ViewModel)** con flujo unidireccional de datos:

`View` → `ViewModel` → `Repository` → `TaskApiService` → `API`

### Estructura de archivos y rutas (`lib/`)
* **Entrada y navegación:**
  * `lib/main.dart`: Punto de entrada que inicializa `TaskApiService`, `RemoteTaskRepository` y `TasksViewModel` mediante `ChangeNotifierProvider`.
  * `lib/app/taskflow_app.dart`: Configura `MaterialApp.router` y las rutas declarativas de `GoRouter`:
    * `/` → `TaskListScreen` (lista principal, búsqueda y filtros).
    * `/new` → `TaskFormScreen` (formulario de creación).
    * `/task/:id` → `TaskDetailScreen` (detalle, edición y eliminación).
    * `/settings` → `SettingsScreen` (nombre del estudiante).
* **Núcleo compartido (`lib/core/`):**
  * `lib/core/app_theme.dart`: Tema visual Material 3 de la aplicación.
  * `lib/core/task_failure.dart`: Clase `TaskFailure` para traducir errores de red y HTTP a mensajes legibles.
  * `lib/core/user_preferences.dart`: Persistencia local con `SharedPreferencesAsync` para guardar el nombre del usuario.
  * `lib/core/settings_screen.dart`: Pantalla de configuración del nombre mostrado en el encabezado.
* **Módulo de tareas (`lib/features/tasks/`):**
  * `domain/task.dart`: Modelo inmutable `Task` con `fromJson`, `toJson` y `copyWith`.
  * `data/task_repository.dart`: Contrato abstracto del repositorio.
  * `data/task_api_service.dart`: Cliente HTTP con `Dio` (`GET`, `POST`, `PATCH`, `DELETE`).
  * `data/remote_task_repository.dart`: Implementación remota que captura `DioException` y `FormatException` y los convierte en `TaskFailure`.
  * `data/local_task_repository.dart`: Repositorio local en memoria.
  * `presentation/tasks_view_model.dart`: Gestiona estado observable (`isLoading`, `isSaving`, `errorMessage`, `query`, `onlyPending`, `visibleTasks`) y operaciones CRUD.
  * `presentation/task_list_screen.dart`: Renderiza carga, error con reintento, lista vacía, lista filtrada y barra superior personalizada.
  * `presentation/task_search_controls.dart`: Campo de búsqueda por título, interruptor *Solo pendientes* y botón *Limpiar filtros*.
  * `presentation/task_detail_screen.dart`: Muestra detalles, alterna completado, abre diálogo de edición de título y confirma eliminación.
  * `presentation/task_form_screen.dart`: Formulario validado (título mínimo 4 caracteres, descripción obligatoria, prioridad y fecha límite opcional).

---

## API y limitaciones
* **URL exacta:** `https://jsonplaceholder.typicode.com/todos`
* **Parámetro de consulta (`userId`):** `6` (devuelve las 20 tareas asignadas a ese perfil).
* **Endpoints utilizados:**
  * `GET /todos?userId=6` — listar tareas del usuario.
  * `POST /todos` — registrar nueva tarea.
  * `PATCH /todos/:id` — actualizar estado o título de una tarea.
  * `DELETE /todos/:id` — eliminar una tarea.
* **Campos JSON recibidos desde la API:** `id` (entero), `title` (texto), `completed` (booleano) y `userId` (entero). Como el servidor público no incluye descripción ni prioridad, `Task.fromJson` asigna `'Sin descripción (API)'` a `description` y `'Sin prioridad (API)'` a `priority`, mapeando `completed` hacia `isCompleted`.
* **Limitaciones conocidas (cambios simulados):**
  1. **Persistencia simulada en escritura:** La API pública `jsonplaceholder.typicode.com` **simula** las peticiones `POST`, `PATCH` y `DELETE` devolviendo respuestas HTTP `201` o `200`, pero **no guarda cambios permanentes en su servidor**. Los cambios se reflejan en la memoria local de `TasksViewModel` y se restablecen al recargar desde la API (`GET /todos`).
  2. **Campos locales:** Los valores de `description` y `priority` editados o creados en la app existen solo en memoria durante la sesión activa.
  3. **Caché offline:** El nombre del estudiante persiste localmente mediante `shared_preferences`, pero la carga de tareas requiere conexión a internet.

---

## Pruebas
El proyecto cuenta con pruebas automatizadas en `test/` (`task_model_test.dart`, `tasks_view_model_test.dart`, `task_widgets_test.dart` y `fake_task_repository.dart`). Para verificar el formato, el análisis estático y las pruebas repetibles:

```bash
dart format lib test
flutter analyze
flutter test
```

* **`flutter analyze`:** Verifica tipos, imports y reglas de estilo sin ejecutar la aplicación.
* **`flutter test`:** Ejecuta las pruebas unitarias del modelo y del `ViewModel`, además de las pruebas de widgets para carga, error con reintento y preferencias.

---

## Capturas

### Lista de tareas y filtros (`/`)
![Lista de tareas y filtros](docs/capturas/lista.png)

### Detalle de tarea (`/task/:id`)
![Detalle de tarea](docs/capturas/detalle.png)

### Formulario de creación (`/new`)
![Formulario de creación](docs/capturas/formulario.png)

### Manejo de errores y reintento
![Manejo de errores](docs/capturas/error.png)