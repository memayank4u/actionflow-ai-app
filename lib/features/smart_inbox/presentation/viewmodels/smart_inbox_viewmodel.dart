import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/agent_repository_impl.dart';
import '../../domain/entities/agent_entities.dart';
import '../../domain/repositories/agent_repository.dart';

final agentRepositoryProvider = Provider<AgentRepository>((ref) {
  return AgentRepositoryImpl(apiClient: ref.watch(apiClientProvider));
});

class SmartInboxState {
  const SmartInboxState({
    this.isProcessing = false,
    this.lastSession,
    this.errorMessage,
  });

  final bool isProcessing;
  final AgentSessionEntity? lastSession;
  final String? errorMessage;

  SmartInboxState copyWith({
    bool? isProcessing,
    AgentSessionEntity? lastSession,
    bool clearSession = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return SmartInboxState(
      isProcessing: isProcessing ?? this.isProcessing,
      lastSession: clearSession ? null : (lastSession ?? this.lastSession),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class SmartInboxViewModel extends Notifier<SmartInboxState> {
  @override
  SmartInboxState build() => const SmartInboxState();

  AgentRepository get _repo => ref.read(agentRepositoryProvider);

  Future<AgentSessionEntity?> processText(
    String inputText, {
    String? timezone,
  }) async {
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      final session = await _repo.processInput(
        inputText: inputText,
        timezone: timezone,
      );
      state = state.copyWith(isProcessing: false, lastSession: session);
      return session;
    } catch (e) {
      state = state.copyWith(isProcessing: false, errorMessage: e.toString());
      return null;
    }
  }

  void clearSession() {
    state = state.copyWith(clearSession: true, clearError: true);
  }
}

final smartInboxViewModelProvider =
    NotifierProvider<SmartInboxViewModel, SmartInboxState>(
      SmartInboxViewModel.new,
    );
