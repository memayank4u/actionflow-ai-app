import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/reminder_repository_impl.dart';
import '../../data/services/reminder_platform_service.dart';
import '../../domain/entities/reminder_entity.dart';
import '../../domain/repositories/reminder_repository.dart';

final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  return ReminderRepositoryImpl(apiClient: ref.watch(apiClientProvider));
});

final reminderPlatformServiceProvider = Provider<ReminderPlatformService>((
  ref,
) {
  return ReminderPlatformService();
});

class RemindersState {
  const RemindersState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final List<ReminderEntity> items;
  final bool isLoading;
  final String? errorMessage;

  RemindersState copyWith({
    List<ReminderEntity>? items,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return RemindersState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class RemindersViewModel extends Notifier<RemindersState> {
  @override
  RemindersState build() {
    Future.microtask(loadReminders);
    return const RemindersState(isLoading: true);
  }

  Future<void> loadReminders() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final items = await ref
          .read(reminderRepositoryProvider)
          .listReminders(status: 'scheduled');
      state = state.copyWith(isLoading: false, items: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<bool> scheduleReminder({
    required String taskId,
    required String taskTitle,
    required DateTime scheduledAt,
  }) async {
    state = state.copyWith(clearError: true);
    try {
      final channel = kIsWeb ? 'web_notification' : 'mobile_local';
      final created = await ref
          .read(reminderRepositoryProvider)
          .createReminder(
            taskId: taskId,
            scheduledAt: scheduledAt,
            channel: channel,
          );
      await ref
          .read(reminderPlatformServiceProvider)
          .scheduleLocalReminder(
            notificationId: created.id.hashCode & 0x7fffffff,
            title: taskTitle,
            body: taskTitle,
            scheduledAtUtc: created.scheduledAt,
          );
      await loadReminders();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<void> deleteReminder(String id) async {
    try {
      await ref.read(reminderRepositoryProvider).deleteReminder(id);
      await loadReminders();
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
    }
  }
}

final remindersViewModelProvider =
    NotifierProvider<RemindersViewModel, RemindersState>(
      RemindersViewModel.new,
    );
