import 'package:flutter/material.dart';

import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/constants.dart';
import 'login_screen.dart';
import 'settings_screen.dart';

/// User profile screen showing avatar/profile image, name, email,
/// account settings, notification preferences, theme selection, and logout.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.provider,
    this.authProvider,
  });

  final ReminderProvider provider;
  final AuthProvider? authProvider;

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Future<void> _showRadiusPicker(BuildContext context) async {
    final settings = provider.settings;
    final selected = await showModalBottomSheet<double>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Default Trigger Radius',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Choose how close you should be to trigger Arrive/Leave alerts.',
                  style: AppTextStyles.mutedCaption(sheetContext),
                ),
                const SizedBox(height: AppSpacing.md),
                ...AppConstants.radiusPresetsMeters.map((preset) {
                  final isCurrent = preset == settings.defaultRadiusMeters;
                  return ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    leading: Icon(
                      isCurrent
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      color: isCurrent
                          ? Theme.of(sheetContext).colorScheme.primary
                          : null,
                    ),
                    title: Text('${preset.toInt()} meters'),
                    onTap: () => Navigator.of(sheetContext).pop(preset),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );

    if (selected != null) {
      await provider.updateSettings(
        settings.copyWith(defaultRadiusMeters: selected),
      );
    }
  }

  Future<void> _confirmClearData(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: const Text('Clear local data?'),
        content: const Text(
          'This removes all saved reminders, places, and resets your preferences on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Clear data'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.clearAllData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local data cleared.')),
      );
    }
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: const Text('Log out?'),
        content: const Text(
          'You will return to the login screen. Your local reminders stay saved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    if (authProvider != null) {
      await authProvider!.signOut();
    }
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => LoginScreen(
          provider: provider,
          authProvider: authProvider,
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    final user = authProvider?.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    final displayName = user?.displayName ?? 'RemindMeThere User';
    final email = user?.email ?? 'Offline-first workspace';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: AppSpacing.screenPadding,
          children: [
        // Hero profile card with avatar, name, email, and stats
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: brightness == Brightness.dark
                ? AppColors.brandGradientDark
                : AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.floating(brightness),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.22),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.7),
                            width: 2.5,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _initials(displayName),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: InkWell(
                          borderRadius: AppRadius.badge,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Profile photo upload is available when connected to cloud storage.',
                                ),
                              ),
                            );
                          },
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.secondaryPurple,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 13,
                              color: AppColors.secondaryPurple,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          displayName,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFFE0E7FF),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (user?.isDemoMode ?? false) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: AppRadius.badge,
                            ),
                            child: Text(
                              user!.isGuest ? 'Demo Guest' : 'Demo Mode',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _ProfileStat(
                    label: 'Active',
                    value: '${provider.activeReminders.length}',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _ProfileStat(
                    label: 'Places',
                    value: '${provider.places.length}',
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  _ProfileStat(
                    label: 'Completed',
                    value: '${provider.completedReminders.length}',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Theme Selection
        Text('Theme', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        _SectionCard(
          padding: AppSpacing.cardPadding,
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.brightness_auto_outlined),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (selection) {
                provider.setThemeMode(selection.first);
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Notification Preferences
        Text(
          'Notification Preferences',
          style: AppTextStyles.sectionTitle(context),
        ),
        const SizedBox(height: AppSpacing.sm),
        _SectionCard(
          child: Column(
            children: [
              SwitchListTile(
                secondary: Icon(
                  Icons.notifications_active_outlined,
                  color: colorScheme.primary,
                ),
                title: Text(
                  'Location alerts',
                  style: AppTextStyles.cardTitle(context),
                ),
                subtitle: Text(
                  'Notify when arriving at or leaving saved places',
                  style: AppTextStyles.mutedCaption(context),
                ),
                value: settings.pushAlertsEnabled,
                onChanged: (enabled) {
                  provider.updateSettings(
                    settings.copyWith(pushAlertsEnabled: enabled),
                  );
                },
              ),
              const Divider(),
              SwitchListTile(
                secondary: Icon(
                  Icons.volume_up_outlined,
                  color: colorScheme.secondary,
                ),
                title: Text(
                  'Sound & vibration',
                  style: AppTextStyles.cardTitle(context),
                ),
                subtitle: Text(
                  'Play an alert chime for triggered reminders',
                  style: AppTextStyles.mutedCaption(context),
                ),
                value: settings.soundEnabled,
                onChanged: (enabled) {
                  provider.updateSettings(
                    settings.copyWith(soundEnabled: enabled),
                  );
                },
              ),
              const Divider(),
              SwitchListTile(
                secondary: Icon(
                  Icons.radar_outlined,
                  color: colorScheme.tertiary,
                ),
                title: Text(
                  'Arrival alerts simulation',
                  style: AppTextStyles.cardTitle(context),
                ),
                subtitle: Text(
                  'Test location triggers on Web & emulators',
                  style: AppTextStyles.mutedCaption(context),
                ),
                value: settings.geofenceSimulationEnabled,
                onChanged: (enabled) {
                  provider.updateSettings(
                    settings.copyWith(geofenceSimulationEnabled: enabled),
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Account Settings
        Text('Account Settings', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        _SectionCard(
          child: Column(
            children: [
              ListTile(
                leading: Icon(Icons.my_location_rounded, color: colorScheme.primary),
                title: Text(
                  'Default trigger radius',
                  style: AppTextStyles.cardTitle(context),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.secondaryContainer,
                        borderRadius: AppRadius.badge,
                      ),
                      child: Text(
                        '${settings.defaultRadiusMeters.toInt()} m',
                        style: AppTextStyles.badgeLabel(
                          colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const Icon(Icons.chevron_right_rounded),
                  ],
                ),
                onTap: () => _showRadiusPicker(context),
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.shield_outlined, color: colorScheme.secondary),
                title: Text(
                  'Privacy & security',
                  style: AppTextStyles.cardTitle(context),
                ),
                subtitle: Text(
                  user?.isDemoMode ?? true
                      ? 'Demo Mode · No passwords are stored'
                      : 'Protected account session',
                  style: AppTextStyles.mutedCaption(context),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Demo Mode keeps data local and never stores passwords.',
                      ),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(Icons.tune_rounded, color: colorScheme.primary),
                title: Text(
                  'All settings',
                  style: AppTextStyles.cardTitle(context),
                ),
                subtitle: Text(
                  'Notifications, location, privacy & app info',
                  style: AppTextStyles.mutedCaption(context),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => SettingsScreen(provider: provider),
                    ),
                  );
                },
              ),
              const Divider(),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: Text(
                  'Clear local data',
                  style: AppTextStyles.cardTitle(context)?.copyWith(
                    color: AppColors.danger,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _confirmClearData(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),

        // Logout button
        OutlinedButton.icon(
          onPressed: () => _confirmLogout(context),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            foregroundColor: AppColors.danger,
            side: BorderSide(color: AppColors.danger.withValues(alpha: 0.45)),
          ),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Logout'),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          '${AppConstants.appName} v${AppConstants.appVersion}',
          style: AppTextStyles.mutedCaption(context),
          textAlign: TextAlign.center,
        ),
      ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.card,
        clipBehavior: Clip.antiAlias,
        child: padding != null ? Padding(padding: padding!, child: child) : child,
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFE0E7FF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
