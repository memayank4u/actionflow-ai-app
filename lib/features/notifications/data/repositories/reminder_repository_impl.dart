import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';

class ReminderDto {
  static ReminderEntity fromJson(Map<String, dynamic> json) {
    return ReminderEntity(
      id: json['id'] as String,
      taskId: json['task_id'] as String,
      userId: json['user_id'] as String,
      scheduledAt: DateTime.parse(json['scheduled_at'] as String),
      channel: json['channel'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class ReminderRepositoryImpl implements ReminderRepository {
  ReminderRepositoryImpl({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<ReminderEntity>> listReminders({
    String? status,
    String? taskId,
  }) async {
    final query = <String, dynamic>{};
    if (status != null) query['status'] = status;
    if (taskId != null) query['task_id'] = taskId;
    final data =
        await _apiClient.get(ApiEndpoints.reminders, queryParameters: query)
            as Map<String, dynamic>;
    return (data['items'] as List<dynamic>)
        .map((e) => ReminderDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ReminderEntity> createReminder({
    required String taskId,
    required DateTime scheduledAt,
    required String channel,
  }) async {
    final data =
        await _apiClient.post(
              ApiEndpoints.reminders,
              data: {
                'task_id': taskId,
                'scheduled_at': scheduledAt.toUtc().toIso8601String(),
                'channel': channel,
              },
            )
            as Map<String, dynamic>;
    return ReminderDto.fromJson(data);
  }

  @override
  Future<void> deleteReminder(String id) =>
      _apiClient.delete(ApiEndpoints.reminderDetail(id));
}
