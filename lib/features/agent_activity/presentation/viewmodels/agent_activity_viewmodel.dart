import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../smart_inbox/domain/entities/agent_entities.dart';
import '../../../smart_inbox/presentation/viewmodels/smart_inbox_viewmodel.dart';

class AgentActivityState {
  const AgentActivityState({
    this.isLoading = false,
    this.sessions = const [],
    this.selectedSession,
    this.errorMessage,
  });

  final bool isLoading;
  final List<AgentSessionSummaryEntity> sessions;
  final AgentSessionEntity? selectedSession;
  final String? errorMessage;

  AgentActivityState copyWith({
    bool? isLoading,
    List<AgentSessionSummaryEntity>? sessions,
    AgentSessionEntity? selectedSession,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AgentActivityState(
      isLoading: isLoading ?? this.isLoading,
      sessions: sessions ?? this.sessions,
      selectedSession: selectedSession ?? this.selectedSession,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AgentActivityViewModel extends Notifier<AgentActivityState> {
  @override
  AgentActivityState build() {
    Future.microtask(loadSessions);
    return const AgentActivityState(isLoading: true);
  }

  Future<void> loadSessions() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final list = await ref.read(agentRepositoryProvider).listSessions();
      state = state.copyWith(isLoading: false, sessions: list);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> selectSession(String sessionId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final detail = await ref
          .read(agentRepositoryProvider)
          .getSession(sessionId);
      state = state.copyWith(isLoading: false, selectedSession: detail);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final agentActivityViewModelProvider =
    NotifierProvider<AgentActivityViewModel, AgentActivityState>(
      AgentActivityViewModel.new,
    );
