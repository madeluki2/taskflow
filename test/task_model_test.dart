import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('Task.fromJson convierte el JSON de la API correctamente', () {
    final json = {
      'id': 101,
      'title': 'Preparar presentación final',
      'completed': true,
      'userId': 6,
    };

    final task = Task.fromJson(json);

    expect(task.id, 101);
    expect(task.title, 'Preparar presentación final');
    expect(task.isCompleted, isTrue);
    expect(task.userId, 6);
    expect(task.description, 'Sin descripción (API)');
    expect(task.priority, 'Sin prioridad (API)');
  });
}
