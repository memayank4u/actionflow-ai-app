class AgentExecutionEntity {
  const AgentExecutionEntity({
    required this.id,
    required this.suggestionId,
    required this.toolName,
    required this.status,
    this.result,
    this.errorMessage,
    required this.executedAt,
  });

  final String id;
  final String suggestionId;
  final String toolName;
  final String status;
  final Map<String, dynamic>? result;
  final String? errorMessage;
  final DateTime executedAt;
}

class AgentSuggestionEntity {
  const AgentSuggestionEntity({
    required this.id,
    required this.sessionId,
    required this.actionType,
    required this.status,
    required this.confidence,
    required this.dueDateConfidence,
    required this.sourceText,
    required this.requiresClarification,
    this.clarificationQuestion,
    required this.payload,
    this.editedPayload,
    required this.createdAt,
    required this.executions,
  });

  final String id;
  final String sessionId;
  final String actionType;
  final String status;
  final double confidence;
  final double dueDateConfidence;
  final String sourceText;
  final bool requiresClarification;
  final String? clarificationQuestion;
  final Map<String, dynamic> payload;
  final Map<String, dynamic>? editedPayload;
  final DateTime createdAt;
  final List<AgentExecutionEntity> executions;

  Map<String, dynamic> get effectivePayload => editedPayload ?? payload;

  String get title => (effectivePayload['title'] as String?) ?? actionType;
  String? get description => effectivePayload['description'] as String?;
  String get priority => (effectivePayload['priority'] as String?) ?? 'medium';
  String? get dueDate => effectivePayload['due_date'] as String?;

  AgentSuggestionEntity copyWith({
    String? status,
    Map<String, dynamic>? editedPayload,
  }) {
    return AgentSuggestionEntity(
      id: id,
      sessionId: sessionId,
      actionType: actionType,
      status: status ?? this.status,
      confidence: confidence,
      dueDateConfidence: dueDateConfidence,
      sourceText: sourceText,
      requiresClarification: requiresClarification,
      clarificationQuestion: clarificationQuestion,
      payload: payload,
      editedPayload: editedPayload ?? this.editedPayload,
      createdAt: createdAt,
      executions: executions,
    );
  }
}

class AgentSessionEntity {
  const AgentSessionEntity({
    required this.id,
    required this.status,
    this.summary,
    required this.providerUsed,
    required this.referenceDate,
    required this.userTimezone,
    required this.inputText,
    this.errorMessage,
    required this.createdAt,
    required this.suggestions,
  });

  final String id;
  final String status;
  final String? summary;
  final String providerUsed;
  final String referenceDate;
  final String userTimezone;
  final String inputText;
  final String? errorMessage;
  final DateTime createdAt;
  final List<AgentSuggestionEntity> suggestions;

  AgentSessionEntity copyWith({
    String? status,
    List<AgentSuggestionEntity>? suggestions,
  }) {
    return AgentSessionEntity(
      id: id,
      status: status ?? this.status,
      summary: summary,
      providerUsed: providerUsed,
      referenceDate: referenceDate,
      userTimezone: userTimezone,
      inputText: inputText,
      errorMessage: errorMessage,
      createdAt: createdAt,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}

class AgentSessionSummaryEntity {
  const AgentSessionSummaryEntity({
    required this.id,
    required this.status,
    this.summary,
    required this.providerUsed,
    required this.referenceDate,
    required this.userTimezone,
    required this.suggestionCount,
    required this.createdAt,
  });

  final String id;
  final String status;
  final String? summary;
  final String providerUsed;
  final String referenceDate;
  final String userTimezone;
  final int suggestionCount;
  final DateTime createdAt;
}
