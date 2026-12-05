import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('formulario pide un título cuando está vacío', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar tarea'));
    await tester.pump();

    expect(
      find.text('Por favor, escribe un título para tu tarea.'),
      findsOneWidget,
    );
  });

  testWidgets('lista muestra estado vacío sin conexión real', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Todavía no tienes tareas asignadas en este perfil.'),
      findsOneWidget,
    );
  });

  testWidgets('lista renderiza tareas cargadas y muestra error al fallar', (
    tester,
  ) async {
    final repository = FakeTaskRepository([
      const Task(
        id: 1,
        title: 'Entregar laboratorio de pruebas',
        description: 'Ejecutar flutter test',
        priority: 'Alta',
        isCompleted: false,
        userId: 6,
      ),
    ]);
    final model = TasksViewModel(repository);
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Entregar laboratorio de pruebas'), findsOneWidget);

    repository.failureToThrow = const TaskFailure(
      'Revisa tu conexión a internet.',
    );
    await model.loadTasks();
    await tester.pump();

    expect(find.text('Revisa tu conexión a internet.'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });
}
