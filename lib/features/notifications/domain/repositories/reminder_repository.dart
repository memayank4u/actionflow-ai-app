import '../entities/reminder_entity.dart';

abstract class ReminderRepository {
  Future<List<ReminderEntity>> listReminders({String? status, String? taskId});

  Future<ReminderEntity> createReminder({
    required String taskId,
    required DateTime scheduledAt,
    required String channel,
  });

  Future<void> deleteReminder(String id);
}
