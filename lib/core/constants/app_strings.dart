class AppStrings {
  const AppStrings._();

  static const String appName = 'ActionFlow AI';
  static const String appTagline =
      'From everyday information to completed actions.';

  // Navigation
  static const String navDashboard = 'Dashboard';
  static const String navInbox = 'Smart Inbox';
  static const String navApprovals = 'Approvals';
  static const String navTasks = 'Tasks';
  static const String navActivity = 'Activity';
  static const String navSettings = 'Settings';

  // Auth
  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle =
      'Sign in to review suggestions and manage your actions.';
  static const String registerTitle = 'Create Account';
  static const String registerSubtitle =
      'Start turning everyday notes into approved actions.';
  static const String fullNameLabel = 'Full Name';
  static const String emailLabel = 'Email Address';
  static const String passwordLabel = 'Password';
  static const String timezoneLabel = 'Timezone (IANA)';
  static const String signInButton = 'Sign In';
  static const String signUpButton = 'Create Account';
  static const String goToRegister = 'New to ActionFlow? Create an account';
  static const String goToLogin = 'Already have an account? Sign in';
  static const String logoutButton = 'Sign Out';

  // Validation
  static const String requiredField = 'This field is required';
  static const String invalidEmail = 'Enter a valid email address';
  static const String passwordTooShort =
      'Password must be at least 8 characters';

  // Dashboard
  static const String dashboardGreeting = 'Today\'s Action Overview';
  static const String kpiTotalTasks = 'Total Tasks';
  static const String kpiDueToday = 'Due Today';
  static const String kpiUpcoming = 'Upcoming';
  static const String kpiCompleted = 'Completed';
  static const String quickPasteAction = 'Open Smart Inbox';
  static const String pendingApprovalsBanner = 'Pending AI Suggestions';
  static const String recentActivityTitle = 'Recent Agent Activity';
  static const String dueRemindersTitle = 'Scheduled Reminders';

  // Smart Inbox
  static const String inboxTitle = 'Smart Inbox';
  static const String inboxHint =
      'Paste content from an email, WhatsApp message, meeting note, or reminder...\nExample: "Finish the homepage by Friday, send updated quotation to client and arrange a meeting for Monday."';
  static const String inboxProcessButton = 'Process with ActionFlow';
  static const String inboxProcessing =
      'Analyzing message and checking dates...';
  static const String inboxLoadSample = 'Try Sample Message';
  static const String sampleMessage =
      'Please finish the homepage by Friday, send the updated quotation to the client and arrange a meeting for Monday.';

  // Approval Center
  static const String approvalTitle = 'Approval Center';
  static const String approvalEmptyTitle = 'All Caught Up';
  static const String approvalEmptySubtitle =
      'No pending AI suggestions right now. Paste text in Smart Inbox to extract new actions.';
  static const String approveButton = 'Approve & Execute';
  static const String editButton = 'Edit';
  static const String rejectButton = 'Reject';
  static const String saveApproveButton = 'Save & Approve';
  static const String clarificationNeeded = 'Clarification Needed';
  static const String confirmDeleteTitle = 'Confirm Destructive Action';
  static const String confirmDeleteBody =
      'This suggestion will delete a task. Are you sure you want to approve and execute it?';
  static const String sourceSnippetLabel = 'Source Text';
  static const String noDueDate = 'No deadline';
  static const String confidenceLabel = 'Confidence';

  // Task Management
  static const String tasksTitle = 'Tasks';
  static const String newTaskButton = 'New Task';
  static const String taskTitleLabel = 'Task Title';
  static const String taskDescriptionLabel = 'Description';
  static const String priorityLabel = 'Priority';
  static const String statusLabel = 'Status';
  static const String dueDateLabel = 'Due Date';
  static const String pickDateButton = 'Select Date';
  static const String clearDateButton = 'Clear';
  static const String saveButton = 'Save';
  static const String cancelButton = 'Cancel';
  static const String completeButton = 'Complete';
  static const String deleteButton = 'Delete';
  static const String searchTasksHint = 'Search tasks...';
  static const String filterAll = 'All';
  static const String filterPending = 'Pending';
  static const String filterCompleted = 'Completed';
  static const String filterToday = 'Today';
  static const String tasksEmptyTitle = 'No Tasks Found';
  static const String tasksEmptySubtitle =
      'Create a task manually or extract tasks from Smart Inbox.';

  // Priority & Status Labels
  static const String priorityLow = 'Low';
  static const String priorityMedium = 'Medium';
  static const String priorityHigh = 'High';
  static const String statusPending = 'Pending';
  static const String statusInProgress = 'In Progress';
  static const String statusCompleted = 'Completed';

  // Agent Activity
  static const String activityTitle = 'Agent Activity';
  static const String activityEmptyTitle = 'No Agent Sessions Yet';
  static const String activityEmptySubtitle =
      'Submitted messages, extracted suggestions, and tool executions will appear here.';

  // Reminders & Notifications
  static const String noScheduledReminders = 'No scheduled reminders yet.';
  static const String scheduleReminderTitle = 'Schedule Reminder';
  static const String reminderSetButton = 'Set Reminder';
  static const String reminderScheduledMsg = 'Reminder scheduled';
  static const String webNotificationNote =
      'Web browser notifications only fire while the browser is open and permission is granted.';
  static const String enableBrowserNotifs = 'Enable Browser Notifications';

  // Settings
  static const String settingsTitle = 'Settings';
  static const String darkModeLabel = 'Dark Theme';
  static const String aiProviderLabel = 'Active AI Provider';
  static const String apiBaseUrlLabel = 'Backend Endpoint';
  static const String updateTimezoneButton = 'Save Profile';

  // Generic States
  static const String retryButton = 'Retry';
  static const String loadingText = 'Loading...';
  static const String unexpectedError =
      'Something went wrong. Please try again.';
  static const String sessionExpired = 'Session expired. Please sign in again.';
  static const String backToOverview = 'Back to Overview';

  // Web Landing Page
  static const String landingBadge = 'HUMAN-IN-THE-LOOP AI PRODUCTIVITY';
  static const String landingNavWorkflow = 'How It Works';
  static const String landingNavFeatures = 'Features';
  static const String landingNavStack = 'Architecture';
  static const String landingGetStarted = 'Get Started';
  static const String landingSignInWorkspace = 'Sign In to Workspace';
  static const String landingTryPreview = 'Try Sample Preview';
  static const String landingHeroTitle =
      'Turn Messy Notes Into Approved Actions.';
  static const String landingHeroSubtitle =
      'Paste content from emails, WhatsApp messages, or meeting notes. ActionFlow AI extracts tasks, deadlines, and reminders—and waits for your approval before executing anything.';
  static const String landingPreviewHeader = 'Interactive Smart Inbox Preview';
  static const String landingPreviewNote =
      'Please finish the homepage by Friday, send the updated quotation to the client and arrange a meeting for Monday.';
  static const String landingPreviewHint =
      'Interactive demo preview. Sign in to sync tasks across Web & Android.';
  static const String landingPreviewReset = 'Reset Preview';
  static const String landingWorkflowTitle =
      'Safe 4-Step Human-in-the-Loop Pipeline';
  static const String landingWorkflowSubtitle =
      'AI handles parsing and scheduling speed while keeping you in full control of every mutation.';
  static const String landingStep1Title = '01 • Smart Inbox';
  static const String landingStep1Body =
      'Paste content from emails, WhatsApp messages, or meeting notes in plain language.';
  static const String landingStep2Title = '02 • Structured Parsing';
  static const String landingStep2Body =
      'Extracts discrete actions, relative dates, priority levels, and confidence scores.';
  static const String landingStep3Title = '03 • Approval Center';
  static const String landingStep3Body =
      'Approve & execute, edit payloads inline, or reject cleanly before database writes.';
  static const String landingStep4Title = '04 • Execute & Sync';
  static const String landingStep4Body =
      'Idempotent execution logs audit history and syncs live across Web and Android.';
  static const String landingFeaturesTitle =
      'Crafted for Modern Web & Mobile UX';
  static const String landingFeatureM3Title = 'Material 3 Tonal UI';
  static const String landingFeatureM3Body =
      'Adaptive navigation rails on desktop Web, bottom bars and draggable sheets on mobile, and shimmer skeletons.';
  static const String landingFeatureSafeTitle = 'Zero Blind AI Mutations';
  static const String landingFeatureSafeBody =
      'Explicit confirmation dialogs on destructive actions, per-user data isolation, and immutable execution logs.';
  static const String landingFeatureSyncTitle = 'Optimistic State Updates';
  static const String landingFeatureSyncBody =
      'Instant checkbox completion and suggestion rejection with automatic rollback on network errors.';
  static const String landingStackTitle =
      'Production-Grade Engineering & Verification';
  static const String landingStackSubtitle =
      'Clean Architecture + MVVM on Flutter paired with FastAPI, SQLAlchemy 2.0, Alembic, and CI/CD.';
  static const String landingMetric1Val = '65 / 65';
  static const String landingMetric1Lbl = 'Backend Pytest Cases (CI)';
  static const String landingMetric2Val = '8 / 8';
  static const String landingMetric2Lbl = 'Flutter Test Cases + 0 Infos';
  static const String landingMetric3Val = 'Android & Web';
  static const String landingMetric3Lbl = 'Verified Live (iOS target ready)';
  static const String landingFooterCtaTitle =
      'Ready to turn raw notes into verified execution?';
  static const String landingCreatedBy = 'Created by Mayank Patel';
  static const String landingLinkedInLabel = 'LinkedIn';
  static const String landingLinkedInUrl =
      'https://www.linkedin.com/in/mayank-patel-756283108/';
  static const String landingGitHubProfileLabel = 'GitHub • memayank4u';
  static const String landingGitHubProfileUrl = 'https://github.com/memayank4u';
  static const String landingAppRepoLabel = 'actionflow-ai-app';
  static const String landingAppRepoUrl =
      'https://github.com/memayank4u/actionflow-ai-app';
  static const String landingApiRepoLabel = 'actionflow-ai-api';
  static const String landingApiRepoUrl =
      'https://github.com/memayank4u/actionflow-ai-api';
}
