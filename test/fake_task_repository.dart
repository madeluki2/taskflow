import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository(this.items, {this.failureToThrow});

  final List<Task> items;
  TaskFailure? failureToThrow;

  @override
  Future<List<Task>> getTasks() async {
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    return List.of(items);
  }

  @override
  void save(Task task) {
    final index = items.indexWhere((item) => item.id == task.id);
    if (index >= 0) items[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    final task = Task(
      id: items.length + 1,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
    );
    items.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    if (failureToThrow != null) {
      throw failureToThrow!;
    }
    items.removeWhere((t) => t.id == id);
  }
}
