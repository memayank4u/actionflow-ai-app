import '../../../../core/constants/api_endpoints.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/agent_entities.dart';
import '../../domain/repositories/agent_repository.dart';

class AgentDto {
  static AgentExecutionEntity executionFromJson(Map<String, dynamic> json) {
    return AgentExecutionEntity(
      id: json['id'] as String,
      suggestionId: json['suggestion_id'] as String,
      toolName: json['tool_name'] as String,
      status: json['status'] as String,
      result: json['result'] as Map<String, dynamic>?,
      errorMessage: json['error_message'] as String?,
      executedAt: DateTime.parse(json['executed_at'] as String),
    );
  }

  static AgentSuggestionEntity suggestionFromJson(Map<String, dynamic> json) {
    final execRaw = (json['executions'] as List<dynamic>?) ?? const [];
    return AgentSuggestionEntity(
      id: json['id'] as String,
      sessionId: json['session_id'] as String,
      actionType: json['action_type'] as String,
      status: json['status'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      dueDateConfidence: (json['due_date_confidence'] as num).toDouble(),
      sourceText: json['source_text'] as String,
      requiresClarification: json['requires_clarification'] as bool,
      clarificationQuestion: json['clarification_question'] as String?,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      editedPayload: json['edited_payload'] != null
          ? Map<String, dynamic>.from(json['edited_payload'] as Map)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
      executions: execRaw
          .map((e) => executionFromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static AgentSessionEntity sessionFromJson(Map<String, dynamic> json) {
    final sugRaw = (json['suggestions'] as List<dynamic>?) ?? const [];
    return AgentSessionEntity(
      id: json['id'] as String,
      status: json['status'] as String,
      summary: json['summary'] as String?,
      providerUsed: json['provider_used'] as String,
      referenceDate: json['reference_date'] as String,
      userTimezone: json['user_timezone'] as String,
      inputText: json['input_text'] as String,
      errorMessage: json['error_message'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      suggestions: sugRaw
          .map((e) => suggestionFromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  static AgentSessionSummaryEntity sessionSummaryFromJson(
    Map<String, dynamic> json,
  ) {
    return AgentSessionSummaryEntity(
      id: json['id'] as String,
      status: json['status'] as String,
      summary: json['summary'] as String?,
      providerUsed: json['provider_used'] as String,
      referenceDate: json['reference_date'] as String,
      userTimezone: json['user_timezone'] as String,
      suggestionCount: (json['suggestion_count'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}

class AgentRepositoryImpl implements AgentRepository {
  AgentRepositoryImpl({required ApiClient apiClient}) : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<AgentSessionEntity> processInput({
    required String inputText,
    String? timezone,
  }) async {
    final body = <String, dynamic>{'input_text': inputText};
    if (timezone != null) body['timezone'] = timezone;
    final data =
        await _apiClient.post(ApiEndpoints.agentProcess, data: body)
            as Map<String, dynamic>;
    return AgentDto.sessionFromJson(data);
  }

  @override
  Future<List<AgentSessionSummaryEntity>> listSessions({String? status}) async {
    final query = <String, dynamic>{'limit': 50};
    if (status != null) query['status'] = status;
    final data =
        await _apiClient.get(ApiEndpoints.agentSessions, queryParameters: query)
            as Map<String, dynamic>;
    return (data['items'] as List<dynamic>)
        .map((e) => AgentDto.sessionSummaryFromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<AgentSessionEntity> getSession(String sessionId) async {
    final data =
        await _apiClient.get(ApiEndpoints.agentSessionDetail(sessionId))
            as Map<String, dynamic>;
    return AgentDto.sessionFromJson(data);
  }

  @override
  Future<AgentExecutionEntity> approveSuggestion(
    String suggestionId, {
    Map<String, dynamic>? editedPayload,
    bool confirmDestructive = false,
    String? idempotencyKey,
  }) async {
    final headers = <String, String>{};
    if (idempotencyKey != null) {
      headers['Idempotency-Key'] = idempotencyKey;
    }
    final data =
        await _apiClient.post(
              ApiEndpoints.approveSuggestion(suggestionId),
              data: {
                'edited_payload': ?editedPayload,
                'confirm_destructive': confirmDestructive,
              },
              headers: headers.isEmpty ? null : headers,
            )
            as Map<String, dynamic>;

    return AgentDto.executionFromJson(
      data['execution'] as Map<String, dynamic>,
    );
  }

  @override
  Future<void> rejectSuggestion(String suggestionId, {String? reason}) async {
    await _apiClient.post(
      ApiEndpoints.rejectSuggestion(suggestionId),
      data: {'reason': ?reason},
    );
  }
}
