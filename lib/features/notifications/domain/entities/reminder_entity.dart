class ReminderEntity {
  const ReminderEntity({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.scheduledAt,
    required this.channel,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String taskId;
  final String userId;
  final DateTime scheduledAt;
  final String channel;
  final String status;
  final DateTime createdAt;
}
