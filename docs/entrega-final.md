# Presentación escrita de TaskFlow

## 1. Proyecto
- Repositorio: https://github.com/madeluki2/taskflow
- APK: `build/app/outputs/flutter-apk/app-release.apk` (51.6 MB, adjunto en la entrega de la plataforma).
- Problema que resuelve: Permite a los estudiantes organizar sus actividades académicas semanales en un solo lugar, distinguir tareas pendientes de completadas por prioridad y filtrar rápidamente qué entregas faltan sin perder el seguimiento.
- Usuario objetivo: Estudiante que planifica y controla sus entregas académicas semanales desde un dispositivo Android.
- Historial: El repositorio remoto cuenta con al menos 16 commits incrementales correspondientes a las sesiones del curso.

## 2. Resultado de la aplicación
![Listado remoto de tareas](capturas/lista.png)
![Detalle de una tarea](capturas/detalle.png)
![Formulario y validación](capturas/formulario.png)
![Error recuperable y Reintentar](capturas/error.png)

- **Listado remoto (`capturas/lista.png`):** Al iniciar la app, consulta la API (`userId = 6`) y muestra las tareas junto con el buscador por título, el filtro **Solo pendientes** y el encabezado personalizado.
- **Detalle de tarea (`capturas/detalle.png`):** Al tocar una tarjeta de la lista, muestra su información completa y permite marcarla como completada, editar su título o eliminarla con confirmación.
- **Formulario y validación (`capturas/formulario.png`):** Al pulsar **Nueva tarea**, despliega el formulario validado (título mínimo de 4 caracteres, descripción obligatoria, prioridad y fecha límite opcional) para registrar nuevos pendientes.
- **Error recuperable (`capturas/error.png`):** Al perder la conexión a internet, muestra el mensaje legible *"Revisa tu conexión a internet."* traducido por `TaskFailure` junto con el botón **Reintentar** para recuperar la lista al reconectar.

## 3. Cómo funciona
- Arquitectura: View → ViewModel → Repository → TaskApiService → API.
- API y endpoint utilizado: `https://jsonplaceholder.typicode.com/todos` mediante los métodos `GET /todos?userId=6` (listar), `POST /todos` (crear), `PATCH /todos/:id` (actualizar) y `DELETE /todos/:id` (eliminar).
- Flujo comprobado: Carga inicial de 20 tareas remotas en `TaskListScreen`, apertura de detalle en `TaskDetailScreen` (`/task/:id`), creación de tarea en `TaskFormScreen` (`/new`) y recuperación ante pérdida de red con el botón **Reintentar**.
- Pruebas: `flutter analyze` finaliza con `No issues found!` y `flutter test` ejecuta las 7 pruebas unitarias y de widgets con resultado `+7: All tests passed!`.
- Limitación conocida: La API pública `jsonplaceholder.typicode.com` simula las operaciones de escritura (`POST`, `PATCH` y `DELETE`) devolviendo códigos HTTP `201` o `200`, pero no persiste los cambios de forma permanente en su servidor; por ello, las modificaciones se mantienen en memoria durante la sesión activa y se restablecen al recargar desde el servidor.