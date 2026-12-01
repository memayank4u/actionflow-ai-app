import '../entities/task_entity.dart';

abstract class TaskRepository {
  Future<TaskPageEntity> listTasks({
    String? status,
    String? priority,
    String? dueFilter,
    String? search,
    int limit = 50,
    int offset = 0,
  });

  Future<TaskEntity> getTask(String id);

  Future<TaskEntity> createTask({
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  });

  Future<TaskEntity> updateTask(
    String id, {
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    bool clearDueDate = false,
  });

  Future<TaskEntity> completeTask(String id);

  Future<void> deleteTask(String id);
}
