import '../entities/agent_entities.dart';

abstract class AgentRepository {
  Future<AgentSessionEntity> processInput({
    required String inputText,
    String? timezone,
  });

  Future<List<AgentSessionSummaryEntity>> listSessions({String? status});

  Future<AgentSessionEntity> getSession(String sessionId);

  Future<AgentExecutionEntity> approveSuggestion(
    String suggestionId, {
    Map<String, dynamic>? editedPayload,
    bool confirmDestructive = false,
    String? idempotencyKey,
  });

  Future<void> rejectSuggestion(String suggestionId, {String? reason});
}
