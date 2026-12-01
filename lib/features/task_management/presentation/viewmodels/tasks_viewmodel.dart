import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/task_repository_impl.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/repositories/task_repository.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepositoryImpl(apiClient: ref.watch(apiClientProvider));
});

class TasksState {
  const TasksState({
    this.items = const [],
    this.summary = TaskSummaryEntity.empty,
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.statusFilter,
    this.dueFilter,
    this.searchQuery = '',
  });

  final List<TaskEntity> items;
  final TaskSummaryEntity summary;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? statusFilter;
  final String? dueFilter;
  final String searchQuery;

  TasksState copyWith({
    List<TaskEntity>? items,
    TaskSummaryEntity? summary,
    bool? isLoading,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? dueFilter,
    bool clearDueFilter = false,
    String? searchQuery,
  }) {
    return TasksState(
      items: items ?? this.items,
      summary: summary ?? this.summary,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      dueFilter: clearDueFilter ? null : (dueFilter ?? this.dueFilter),
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class TasksViewModel extends Notifier<TasksState> {
  @override
  TasksState build() {
    Future.microtask(loadTasks);
    return const TasksState(isLoading: true);
  }

  TaskRepository get _repo => ref.read(taskRepositoryProvider);

  Future<void> loadTasks() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final page = await _repo.listTasks(
        status: state.statusFilter,
        dueFilter: state.dueFilter,
        search: state.searchQuery,
      );
      state = state.copyWith(
        items: page.items,
        summary: page.summary,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> setFilters({
    String? status,
    String? dueFilter,
    String? search,
  }) async {
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
      dueFilter: dueFilter,
      clearDueFilter: dueFilter == null,
      searchQuery: search ?? state.searchQuery,
    );
    await loadTasks();
  }

  Future<bool> createTask({
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.createTask(
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
      );
      state = state.copyWith(isSubmitting: false);
      await loadTasks();
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> updateTask(
    String id, {
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _repo.updateTask(
        id,
        title: title,
        description: description,
        priority: priority,
        status: status,
        dueDate: dueDate,
        clearDueDate: clearDueDate,
      );
      state = state.copyWith(isSubmitting: false);
      await loadTasks();
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> completeTask(String id) async {
    final previous = state;
    final optimisticItems = state.items
        .map(
          (t) => t.id == id
              ? t.copyWith(status: 'completed', completedAt: DateTime.now())
              : t,
        )
        .toList();
    state = state.copyWith(
      items: optimisticItems,
      summary: state.summary.copyWith(completed: state.summary.completed + 1),
      clearError: true,
    );
    try {
      await _repo.completeTask(id);
      await loadTasks();
      return true;
    } catch (e) {
      state = previous.copyWith(errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> deleteTask(String id) async {
    try {
      await _repo.deleteTask(id);
      await loadTasks();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString());
      return false;
    }
  }
}

final tasksViewModelProvider = NotifierProvider<TasksViewModel, TasksState>(
  TasksViewModel.new,
);
