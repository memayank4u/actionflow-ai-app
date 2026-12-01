class ApiEndpoints {
  const ApiEndpoints._();

  static const String health = '/health';

  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String me = '/auth/me';

  static const String agentProcess = '/agent/process';
  static const String agentSessions = '/agent/sessions';
  static String agentSessionDetail(String id) => '/agent/sessions/$id';
  static String approveSuggestion(String id) =>
      '/agent/suggestions/$id/approve';
  static String rejectSuggestion(String id) => '/agent/suggestions/$id/reject';

  static const String tasks = '/tasks';
  static String taskDetail(String id) => '/tasks/$id';
  static String completeTask(String id) => '/tasks/$id/complete';

  static const String reminders = '/reminders';
  static String reminderDetail(String id) => '/reminders/$id';
}
