import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../authentication/presentation/viewmodels/auth_viewmodel.dart';
import '../../../notifications/presentation/viewmodels/reminders_viewmodel.dart';

class SettingsView extends ConsumerStatefulWidget {
  const SettingsView({super.key});

  @override
  ConsumerState<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends ConsumerState<SettingsView> {
  final _nameCtrl = TextEditingController();
  final _tzCtrl = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _tzCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authViewModelProvider);
    final isDark = ref.watch(isDarkModeProvider);
    final user = authState.user;

    if (user != null && !_seeded) {
      _nameCtrl.text = user.name;
      _tzCtrl.text = user.timezone;
      _seeded = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      body: SingleChildScrollView(
        padding: AppSpacing.pagePadding,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: AppSpacing.cardPadding,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: AppStrings.fullNameLabel,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextField(
                          controller: _tzCtrl,
                          decoration: const InputDecoration(
                            labelText: AppStrings.timezoneLabel,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton(
                          onPressed: authState.isLoading
                              ? null
                              : () async {
                                  await ref
                                      .read(authViewModelProvider.notifier)
                                      .updateProfile(
                                        name: _nameCtrl.text.trim(),
                                        timezone: _tzCtrl.text.trim(),
                                      );
                                },
                          child: const Text(AppStrings.updateTimezoneButton),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: const Text(AppStrings.darkModeLabel),
                        value: isDark,
                        onChanged: (v) =>
                            ref.read(isDarkModeProvider.notifier).toggle(v),
                      ),
                      ListTile(
                        title: const Text(AppStrings.aiProviderLabel),
                        subtitle: Text(user?.preferredAiProvider ?? 'mock'),
                      ),
                      const ListTile(
                        title: Text(AppStrings.apiBaseUrlLabel),
                        subtitle: Text(AppConfig.apiBaseUrl),
                      ),
                      if (kIsWeb)
                        ListTile(
                          title: const Text(AppStrings.enableBrowserNotifs),
                          subtitle: const Text(AppStrings.webNotificationNote),
                          trailing: OutlinedButton(
                            onPressed: () => ref
                                .read(reminderPlatformServiceProvider)
                                .requestPermissions(),
                            child: const Text(AppStrings.enableBrowserNotifs),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(authViewModelProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text(AppStrings.logoutButton),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
