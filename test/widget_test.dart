import 'package:actionflow_ai/core/constants/app_strings.dart';
import 'package:actionflow_ai/core/providers/core_providers.dart';
import 'package:actionflow_ai/core/widgets/adaptive_overlay.dart';
import 'package:actionflow_ai/core/widgets/shimmer_skeletons.dart';
import 'package:actionflow_ai/features/approval_center/presentation/viewmodels/approval_center_viewmodel.dart';
import 'package:actionflow_ai/features/authentication/domain/entities/user_entity.dart';
import 'package:actionflow_ai/features/authentication/domain/repositories/auth_repository.dart';
import 'package:actionflow_ai/features/authentication/presentation/viewmodels/auth_viewmodel.dart';
import 'package:actionflow_ai/features/landing/presentation/views/landing_view.dart';
import 'package:actionflow_ai/features/smart_inbox/domain/entities/agent_entities.dart';
import 'package:actionflow_ai/features/smart_inbox/domain/repositories/agent_repository.dart';
import 'package:actionflow_ai/features/smart_inbox/presentation/viewmodels/smart_inbox_viewmodel.dart';
import 'package:actionflow_ai/features/smart_inbox/presentation/views/smart_inbox_view.dart';
import 'package:actionflow_ai/features/task_management/domain/entities/task_entity.dart';
import 'package:actionflow_ai/features/task_management/domain/repositories/task_repository.dart';
import 'package:actionflow_ai/features/task_management/presentation/viewmodels/tasks_viewmodel.dart';
import 'package:actionflow_ai/features/notifications/domain/entities/reminder_entity.dart';
import 'package:actionflow_ai/features/notifications/domain/repositories/reminder_repository.dart';
import 'package:actionflow_ai/features/notifications/presentation/viewmodels/reminders_viewmodel.dart';
import 'package:actionflow_ai/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepository implements AuthRepository {
  bool loggedIn = false;

  final _user = UserEntity(
    id: 'user-1',
    name: 'Alex',
    email: 'alex@example.com',
    timezone: 'Asia/Kolkata',
    preferredAiProvider: 'mock',
    createdAt: DateTime.utc(2026, 12, 1),
  );

  @override
  bool hasStoredSession() => loggedIn;

  @override
  Future<UserEntity> getMe() async => _user;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    loggedIn = true;
    return AuthSessionEntity(accessToken: 'tok', user: _user);
  }

  @override
  Future<void> logout() async {
    loggedIn = false;
  }

  @override
  Future<AuthSessionEntity> register({
    required String name,
    required String email,
    required String password,
    required String timezone,
  }) async {
    loggedIn = true;
    return AuthSessionEntity(accessToken: 'tok', user: _user);
  }

  @override
  Future<UserEntity> updateProfile({String? name, String? timezone}) async =>
      _user;
}

class _FakeTaskRepository implements TaskRepository {
  bool shouldFailComplete = false;
  final List<TaskEntity> storedTasks = [];

  @override
  Future<TaskEntity> completeTask(String id) async {
    if (shouldFailComplete) {
      throw Exception('Complete failed');
    }
    final existing = storedTasks.firstWhere((t) => t.id == id);
    final updated = existing.copyWith(status: 'completed');
    final idx = storedTasks.indexWhere((t) => t.id == id);
    storedTasks[idx] = updated;
    return updated;
  }

  @override
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    String priority = 'medium',
    DateTime? dueDate,
  }) async => throw UnimplementedError();

  @override
  Future<void> deleteTask(String id) async {}

  @override
  Future<TaskEntity> getTask(String id) async => throw UnimplementedError();

  @override
  Future<TaskPageEntity> listTasks({
    String? status,
    String? priority,
    String? dueFilter,
    String? search,
    int limit = 50,
    int offset = 0,
  }) async => TaskPageEntity(
    items: List.of(storedTasks),
    total: storedTasks.length,
    summary: TaskSummaryEntity(
      total: storedTasks.length,
      dueToday: 0,
      upcoming: storedTasks.where((t) => t.status == 'pending').length,
      completed: storedTasks.where((t) => t.status == 'completed').length,
    ),
  );

  @override
  Future<TaskEntity> updateTask(
    String id, {
    String? title,
    String? description,
    String? priority,
    String? status,
    DateTime? dueDate,
    bool clearDueDate = false,
  }) async => throw UnimplementedError();
}

class _FakeAgentRepository implements AgentRepository {
  bool shouldFail = false;
  bool shouldFailReject = false;
  List<AgentSessionEntity> storedSessions = [];

  @override
  Future<AgentExecutionEntity> approveSuggestion(
    String suggestionId, {
    Map<String, dynamic>? editedPayload,
    bool confirmDestructive = false,
    String? idempotencyKey,
  }) async => AgentExecutionEntity(
    id: 'exec-1',
    suggestionId: suggestionId,
    toolName: 'create_task',
    status: 'succeeded',
    executedAt: DateTime.utc(2026, 12, 1),
  );

  @override
  Future<AgentSessionEntity> getSession(String sessionId) async =>
      storedSessions.firstWhere((s) => s.id == sessionId);

  @override
  Future<List<AgentSessionSummaryEntity>> listSessions({
    String? status,
  }) async => storedSessions
      .map(
        (s) => AgentSessionSummaryEntity(
          id: s.id,
          status: s.status,
          summary: s.summary,
          providerUsed: s.providerUsed,
          referenceDate: s.referenceDate,
          userTimezone: s.userTimezone,
          suggestionCount: s.suggestions.length,
          createdAt: s.createdAt,
        ),
      )
      .toList();

  @override
  Future<AgentSessionEntity> processInput({
    required String inputText,
    String? timezone,
  }) async {
    if (shouldFail) {
      throw Exception('Simulated API outage');
    }
    return AgentSessionEntity(
      id: 'sess-1',
      status: 'awaiting_approval',
      summary: '2 actions identified',
      providerUsed: 'mock',
      referenceDate: '2026-12-01',
      userTimezone: 'Asia/Kolkata',
      inputText: inputText,
      createdAt: DateTime.utc(2026, 12, 1),
      suggestions: [
        AgentSuggestionEntity(
          id: 'sug-1',
          sessionId: 'sess-1',
          actionType: 'create_task',
          status: 'pending',
          confidence: 0.96,
          dueDateConfidence: 0.94,
          sourceText: 'Finish homepage by Friday',
          requiresClarification: false,
          payload: const {
            'title': 'Finish homepage',
            'priority': 'high',
            'due_date': '2026-12-04',
          },
          createdAt: DateTime.utc(2026, 12, 1),
          executions: const [],
        ),
      ],
    );
  }

  @override
  Future<void> rejectSuggestion(String suggestionId, {String? reason}) async {
    if (shouldFailReject) {
      throw Exception('Reject failed');
    }
    storedSessions = storedSessions
        .map(
          (s) => s.copyWith(
            suggestions: s.suggestions
                .map(
                  (item) => item.id == suggestionId
                      ? item.copyWith(status: 'rejected')
                      : item,
                )
                .toList(),
          ),
        )
        .toList();
  }
}

class _FakeReminderRepository implements ReminderRepository {
  @override
  Future<ReminderEntity> createReminder({
    required String taskId,
    required DateTime scheduledAt,
    required String channel,
  }) async => throw UnimplementedError();

  @override
  Future<void> deleteReminder(String id) async {}

  @override
  Future<List<ReminderEntity>> listReminders({
    String? status,
    String? taskId,
  }) async => [];
}

void main() {
  testWidgets(
    'Shows login screen when unauthenticated and validates empty form',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(_FakeAuthRepository()),
          ],
          child: const ActionFlowApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.signInButton), findsOneWidget);
      await tester.tap(find.text(AppStrings.signInButton));
      await tester.pump();
      expect(find.text(AppStrings.requiredField), findsNWidgets(2));
    },
  );

  testWidgets(
    'SmartInboxView displays extracted suggestions and handles API errors',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeAgent = _FakeAgentRepository();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(
              _FakeAuthRepository()..loggedIn = true,
            ),
            agentRepositoryProvider.overrideWithValue(fakeAgent),
            taskRepositoryProvider.overrideWithValue(_FakeTaskRepository()),
            reminderRepositoryProvider.overrideWithValue(
              _FakeReminderRepository(),
            ),
          ],
          child: const MaterialApp(home: Scaffold(body: SmartInboxView())),
        ),
      );

      await tester.tap(find.text(AppStrings.inboxLoadSample));
      await tester.pump();
      await tester.tap(find.text(AppStrings.inboxProcessButton));
      await tester.pumpAndSettle();

      expect(find.text('2 actions identified'), findsOneWidget);
      expect(find.text('Finish homepage'), findsOneWidget);

      fakeAgent.shouldFail = true;
      await tester.tap(find.text(AppStrings.inboxProcessButton));
      await tester.pumpAndSettle();

      expect(find.textContaining('Simulated API outage'), findsOneWidget);
    },
  );

  testWidgets(
    'Responsive shell switches between NavigationBar (mobile) and NavigationRail (web)',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeAuth = _FakeAuthRepository()..loggedIn = true;

      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            authRepositoryProvider.overrideWithValue(fakeAuth),
            agentRepositoryProvider.overrideWithValue(_FakeAgentRepository()),
            taskRepositoryProvider.overrideWithValue(_FakeTaskRepository()),
            reminderRepositoryProvider.overrideWithValue(
              _FakeReminderRepository(),
            ),
          ],
          child: const ActionFlowApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('Shimmer skeletons render without CircularProgressIndicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: DashboardSkeleton())),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ShimmerScope), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: CardListSkeleton(itemCount: 3))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(ShimmerScope), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('Adaptive overlay uses BottomSheet on mobile and Dialog on web', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => FilledButton(
              onPressed: () => showAdaptiveFormDialog<bool>(
                context: ctx,
                title: 'Form Title',
                contentBuilder: (_) => const Text('Form Body'),
                actionsBuilder: (dialogCtx) => [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx, false),
                    child: const Text('Close'),
                  ),
                ],
              ),
              child: const Text('Open Form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  test(
    'TasksViewModel completes optimistically and rolls back on failure',
    () async {
      final fakeTaskRepo = _FakeTaskRepository()
        ..storedTasks.add(
          TaskEntity(
            id: 't-1',
            userId: 'user-1',
            title: 'Deploy release',
            status: 'pending',
            priority: 'high',
            createdAt: DateTime.utc(2026, 12, 1),
            updatedAt: DateTime.utc(2026, 12, 1),
          ),
        );
      final container = ProviderContainer(
        overrides: [
          taskRepositoryProvider.overrideWithValue(fakeTaskRepo),
          reminderRepositoryProvider.overrideWithValue(
            _FakeReminderRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container.read(tasksViewModelProvider.notifier).loadTasks();
      expect(container.read(tasksViewModelProvider).summary.completed, 0);

      fakeTaskRepo.shouldFailComplete = true;
      await container.read(tasksViewModelProvider.notifier).completeTask('t-1');
      final rolledBack = container.read(tasksViewModelProvider);
      expect(rolledBack.items.first.status, 'pending');
      expect(rolledBack.summary.completed, 0);
      expect(rolledBack.errorMessage, isNotNull);

      fakeTaskRepo.shouldFailComplete = false;
      await container.read(tasksViewModelProvider.notifier).completeTask('t-1');
      final completed = container.read(tasksViewModelProvider);
      expect(completed.items.first.status, 'completed');
      expect(completed.summary.completed, 1);
    },
  );

  test(
    'ApprovalCenterViewModel rejects optimistically and rolls back on error',
    () async {
      final fakeAgent = _FakeAgentRepository()
        ..storedSessions = [
          AgentSessionEntity(
            id: 'sess-1',
            status: 'awaiting_approval',
            providerUsed: 'mock',
            referenceDate: '2026-12-01',
            userTimezone: 'Asia/Kolkata',
            inputText: 'Review docs',
            createdAt: DateTime.utc(2026, 12, 1),
            suggestions: [
              AgentSuggestionEntity(
                id: 'sug-1',
                sessionId: 'sess-1',
                actionType: 'create_task',
                status: 'pending',
                confidence: 0.9,
                dueDateConfidence: 0.9,
                sourceText: 'Review docs',
                requiresClarification: false,
                payload: const {'title': 'Review docs'},
                createdAt: DateTime.utc(2026, 12, 1),
                executions: const [],
              ),
            ],
          ),
        ];

      final container = ProviderContainer(
        overrides: [
          agentRepositoryProvider.overrideWithValue(fakeAgent),
          taskRepositoryProvider.overrideWithValue(_FakeTaskRepository()),
          reminderRepositoryProvider.overrideWithValue(
            _FakeReminderRepository(),
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(approvalCenterViewModelProvider.notifier)
          .loadPending();
      expect(
        container.read(approvalCenterViewModelProvider).pendingSuggestionCount,
        1,
      );

      fakeAgent.shouldFailReject = true;
      final okFail = await container
          .read(approvalCenterViewModelProvider.notifier)
          .rejectSuggestion('sug-1');
      expect(okFail, isFalse);
      expect(
        container.read(approvalCenterViewModelProvider).pendingSuggestionCount,
        1,
      );

      fakeAgent.shouldFailReject = false;
      final okSuccess = await container
          .read(approvalCenterViewModelProvider.notifier)
          .rejectSuggestion('sug-1');
      expect(okSuccess, isTrue);
      expect(
        container.read(approvalCenterViewModelProvider).pendingSuggestionCount,
        0,
      );
    },
  );

  testWidgets(
    'LandingView renders responsive hero, interactive preview, and auth CTAs',
    (tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(1280, 900);
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(const MaterialApp(home: LandingView()));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.landingHeroTitle), findsOneWidget);
      expect(find.text(AppStrings.signInButton), findsWidgets);
      expect(find.text(AppStrings.landingGetStarted), findsOneWidget);
      expect(find.text('Finish the homepage'), findsOneWidget);
      expect(find.text(AppStrings.landingCreatedBy), findsOneWidget);
      expect(find.text(AppStrings.landingLinkedInLabel), findsOneWidget);
      expect(find.text(AppStrings.landingGitHubProfileLabel), findsOneWidget);

      await tester.tap(find.text(AppStrings.approveButton).first);
      await tester.pumpAndSettle();
      expect(find.text('Approved in preview'), findsOneWidget);

      await tester.tap(find.text(AppStrings.landingPreviewReset));
      await tester.pumpAndSettle();
      expect(find.text('Approved in preview'), findsNothing);

      tester.view.physicalSize = const Size(390, 844);
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.landingHeroTitle), findsOneWidget);
    },
  );
}
