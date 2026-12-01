class TaskEntity {
  const TaskEntity({
    required this.id,
    required this.userId,
    this.sourceSessionId,
    required this.title,
    this.description,
    required this.priority,
    required this.status,
    this.dueDate,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String? sourceSessionId;
  final String title;
  final String? description;
  final String priority;
  final String status;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  TaskEntity copyWith({
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    DateTime? completedAt,
    DateTime? updatedAt,
  }) {
    return TaskEntity(
      id: id,
      userId: userId,
      sourceSessionId: sourceSessionId,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class TaskSummaryEntity {
  const TaskSummaryEntity({
    required this.total,
    required this.dueToday,
    required this.upcoming,
    required this.completed,
  });

  final int total;
  final int dueToday;
  final int upcoming;
  final int completed;

  static const empty = TaskSummaryEntity(
    total: 0,
    dueToday: 0,
    upcoming: 0,
    completed: 0,
  );

  TaskSummaryEntity copyWith({
    int? total,
    int? dueToday,
    int? upcoming,
    int? completed,
  }) {
    return TaskSummaryEntity(
      total: total ?? this.total,
      dueToday: dueToday ?? this.dueToday,
      upcoming: upcoming ?? this.upcoming,
      completed: completed ?? this.completed,
    );
  }
}

class TaskPageEntity {
  const TaskPageEntity({
    required this.items,
    required this.total,
    required this.summary,
  });

  final List<TaskEntity> items;
  final int total;
  final TaskSummaryEntity summary;
}
