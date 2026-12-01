import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../smart_inbox/domain/entities/agent_entities.dart';
import '../../../smart_inbox/presentation/viewmodels/smart_inbox_viewmodel.dart';
import '../../../task_management/presentation/viewmodels/tasks_viewmodel.dart';

class ApprovalCenterState {
  const ApprovalCenterState({
    this.isLoading = false,
    this.busySuggestionId,
    this.pendingSessions = const [],
    this.errorMessage,
    this.statusMessage,
  });

  final bool isLoading;
  final String? busySuggestionId;
  final List<AgentSessionEntity> pendingSessions;
  final String? errorMessage;
  final String? statusMessage;

  int get pendingSuggestionCount {
    var count = 0;
    for (final s in pendingSessions) {
      count += s.suggestions.where((item) => item.status == 'pending').length;
    }
    return count;
  }

  ApprovalCenterState copyWith({
    bool? isLoading,
    String? busySuggestionId,
    bool clearBusy = false,
    List<AgentSessionEntity>? pendingSessions,
    String? errorMessage,
    bool clearError = false,
    String? statusMessage,
    bool clearStatus = false,
  }) {
    return ApprovalCenterState(
      isLoading: isLoading ?? this.isLoading,
      busySuggestionId: clearBusy
          ? null
          : (busySuggestionId ?? this.busySuggestionId),
      pendingSessions: pendingSessions ?? this.pendingSessions,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
    );
  }
}

class ApprovalCenterViewModel extends Notifier<ApprovalCenterState> {
  static const _uuid = Uuid();

  @override
  ApprovalCenterState build() {
    Future.microtask(loadPending);
    return const ApprovalCenterState(isLoading: true);
  }

  Future<void> loadPending({bool silent = false}) async {
    if (!silent) {
      state = state.copyWith(isLoading: true, clearError: true);
    }
    try {
      final repo = ref.read(agentRepositoryProvider);
      final summaries = await repo.listSessions(status: 'awaiting_approval');
      final details = await Future.wait(
        summaries.map((item) => repo.getSession(item.id)),
      );
      state = state.copyWith(isLoading: false, pendingSessions: details);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> approveSuggestion(
    String suggestionId, {
    Map<String, dynamic>? editedPayload,
    bool confirmDestructive = false,
  }) async {
    state = state.copyWith(
      busySuggestionId: suggestionId,
      clearError: true,
      clearStatus: true,
    );
    try {
      await ref
          .read(agentRepositoryProvider)
          .approveSuggestion(
            suggestionId,
            editedPayload: editedPayload,
            confirmDestructive: confirmDestructive,
            idempotencyKey: 'ui-$suggestionId-${_uuid.v4()}',
          );
      state = state.copyWith(clearBusy: true);
      await Future.wait([
        loadPending(),
        ref.read(tasksViewModelProvider.notifier).loadTasks(),
      ]);
      return true;
    } catch (e) {
      state = state.copyWith(clearBusy: true, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> rejectSuggestion(String suggestionId, {String? reason}) async {
    final previousSessions = state.pendingSessions;
    final optimisticSessions = previousSessions
        .map(
          (session) => session.copyWith(
            suggestions: session.suggestions
                .map(
                  (item) => item.id == suggestionId
                      ? item.copyWith(status: 'rejected')
                      : item,
                )
                .toList(),
          ),
        )
        .toList();

    state = state.copyWith(
      pendingSessions: optimisticSessions,
      busySuggestionId: suggestionId,
      clearError: true,
      clearStatus: true,
    );
    try {
      await ref
          .read(agentRepositoryProvider)
          .rejectSuggestion(suggestionId, reason: reason);
      state = state.copyWith(clearBusy: true);
      await loadPending(silent: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        pendingSessions: previousSessions,
        clearBusy: true,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final approvalCenterViewModelProvider =
    NotifierProvider<ApprovalCenterViewModel, ApprovalCenterState>(
      ApprovalCenterViewModel.new,
    );
