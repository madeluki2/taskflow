import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('lista vacía después de cargar cero tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('carga exitosa guarda las tareas en el ViewModel', () async {
    const sampleTask = Task(
      id: 1,
      title: 'Estudiar pruebas unitarias',
      description: 'Revisar flutter_test',
      priority: 'Alta',
      isCompleted: false,
      userId: 6,
    );
    final model = TasksViewModel(FakeTaskRepository([sampleTask]));

    await model.loadTasks();

    expect(model.tasks.length, 1);
    expect(model.tasks.first.title, 'Estudiar pruebas unitarias');
    expect(model.isEmpty, isFalse);
    expect(model.errorMessage, isNull);
  });

  test('guarda errorMessage cuando getTasks lanza TaskFailure', () async {
    final repository = FakeTaskRepository(
      [],
      failureToThrow: const TaskFailure('Revisa tu conexión a internet.'),
    );
    final model = TasksViewModel(repository);

    await model.loadTasks();

    expect(model.tasks, isEmpty);
    expect(model.errorMessage, 'Revisa tu conexión a internet.');
    expect(model.isLoading, isFalse);
  });
}
