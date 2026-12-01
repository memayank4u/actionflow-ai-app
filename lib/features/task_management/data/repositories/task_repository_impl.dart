import 'package:intl/intl.dart';

import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

class TaskDto {
  static TaskEntity fromJson(Map<String, dynamic> json) {
    final dueRaw = json['due_date'] as String?;
    final completedRaw = json['completed_at'] as String?;
    return TaskEntity(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sourceSessionId: json['source_session_id'] as String?,
      title: json['title'] as String,
      description: json['description'] as String?,
      priority: json['priority'] as String,
      status: json['status'] as String,
      dueDate: dueRaw != null ? DateTime.parse(dueRaw) : null,
      completedAt: completedRaw != null ? DateTime.parse(completedRaw) : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static TaskSummaryEntity summaryFromJson(Map<String, dynamic> json) {
    return TaskSummaryEntity(
      total: (json['total'] as num?)?.toInt() ?? 0,
      dueToday: (json['due_today'] as num?)?.toInt() ?? 0,
      upcoming: (json['upcoming'] as num?)?.toInt() ?? 0,
      completed: (json['completed'] as num?)?.toInt() ?? 0,
    );
  }
}

class TaskRepositoryImpl implements TaskRepository {
  TaskRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;
  static final _dateFmt = DateFormat('yyyy-MM-dd');

  @override
  Future<TaskPageEntity> listTasks({
    String? status,
    String? priority,
    String? dueFilter,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async {
    final query = <String, dynamic>{'limit': limit, 'offset': offset};
    if (status != null && status.isNotEmpty) query['status'] = status;
    if (priority != null && priority.isNotEmpty) query['priority'] = priority;
    if (dueFilter != null && dueFilter.isNotEmpty) {
      query['due_filter'] = dueFilter;
    }
    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final data =
        await _apiClient.get(ApiEndpoints.tasks, queryParameters: query)
            as Map<String, dynamic>;
    final items = (data['items'] as List<dynamic>)
        .map((e) => TaskDto.fromJson(e as Map<String, dynamic>))
        .toList();
    return TaskPageEntity(
      items: items,
      total: (data['total'] as num).toInt(),
      summary: TaskDto.summaryFromJson(data['summary'] as Map<String, dynamic>),
    );
  }

  @override
  Future<TaskEntity> getTask(String id) async {
    final data =
        await _apiClient.get(ApiEndpoints.taskDetail(id))
            as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  }) async {
    final data =
        await _apiClient.post(
              ApiEndpoints.tasks,
              data: {
                'title': title,
                'description': description,
                'priority': priority,
                'due_date': dueDate != null ? _dateFmt.format(dueDate) : null,
              },
            )
            as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskEntity> updateTask(
    String id, {
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    final body = <String, dynamic>{};
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    if (priority != null) body['priority'] = priority;
    if (status != null) body['status'] = status;
    if (clearDueDate) {
      body['clear_due_date'] = true;
    } else if (dueDate != null) {
      body['due_date'] = _dateFmt.format(dueDate);
    }
    final data =
        await _apiClient.patch(ApiEndpoints.taskDetail(id), data: body)
            as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskEntity> completeTask(String id) async {
    final data =
        await _apiClient.post(ApiEndpoints.completeTask(id))
            as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<void> deleteTask(String id) =>
      _apiClient.delete(ApiEndpoints.taskDetail(id));
}
