import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../services/location_permission_service.dart';
import '../services/notification_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/constants.dart';

/// Complete settings screen with theme selection, notification preferences,
/// location settings, privacy information, and app information.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.provider});

  final ReminderProvider provider;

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

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: provider,
      builder: (context, _) {
        final settings = provider.settings;
        final colorScheme = Theme.of(context).colorScheme;
        final brightness = Theme.of(context).brightness;
        final locGranted =
            provider.locationPermissionStatus == LocationPermissionStatus.granted;
        final notifGranted = provider.notificationPermissionStatus ==
            NotificationPermissionStatus.granted;

        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  // Theme Selection
                  Text(
                    'Theme Selection',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(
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
                  _SettingsCard(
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
                        ListTile(
                          leading: Icon(
                            notifGranted
                                ? Icons.verified_outlined
                                : Icons.notifications_paused_outlined,
                            color: notifGranted
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                          title: Text(
                            'Notification permission',
                            style: AppTextStyles.cardTitle(context),
                          ),
                          subtitle: Text(
                            notifGranted ? 'Granted' : 'Tap to enable alerts',
                            style: AppTextStyles.mutedCaption(context),
                          ),
                          trailing: notifGranted
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.success,
                                )
                              : TextButton(
                                  onPressed:
                                      provider.requestNotificationPermission,
                                  child: const Text('Allow'),
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Location Settings
                  Text(
                    'Location Settings',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.radar_outlined,
                            color: colorScheme.primary,
                          ),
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
                          leading: Icon(
                            locGranted
                                ? Icons.gps_fixed_rounded
                                : Icons.gps_not_fixed_rounded,
                            color: locGranted
                                ? AppColors.success
                                : AppColors.warning,
                          ),
                          title: Text(
                            'Location permission',
                            style: AppTextStyles.cardTitle(context),
                          ),
                          subtitle: Text(
                            locGranted
                                ? 'Active for Arrive/Leave triggers'
                                : 'Tap to grant location access',
                            style: AppTextStyles.mutedCaption(context),
                          ),
                          trailing: locGranted
                              ? const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.success,
                                )
                              : TextButton(
                                  onPressed:
                                      provider.requestLocationPermission,
                                  child: const Text('Enable'),
                                ),
                        ),
                        const Divider(),
                        SwitchListTile(
                          secondary: Icon(
                            Icons.science_outlined,
                            color: colorScheme.tertiary,
                          ),
                          title: Text(
                            'Arrival alerts simulation',
                            style: AppTextStyles.cardTitle(context),
                          ),
                          subtitle: Text(
                            'Test geofence triggers on Web & emulators',
                            style: AppTextStyles.mutedCaption(context),
                          ),
                          value: settings.geofenceSimulationEnabled,
                          onChanged: (enabled) {
                            provider.updateSettings(
                              settings.copyWith(
                                geofenceSimulationEnabled: enabled,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxl),

                  // Privacy Information
                  Text(
                    'Privacy Information',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.shield_outlined,
                            color: colorScheme.secondary,
                          ),
                          title: Text(
                            'Offline-first & Demo Mode',
                            style: AppTextStyles.cardTitle(context),
                          ),
                          subtitle: Text(
                            'Reminders, places, and preferences stay on your device. No passwords are stored.',
                            style: AppTextStyles.mutedCaption(context),
                          ),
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

                  // App Information
                  Text(
                    'App Information',
                    style: AppTextStyles.sectionTitle(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingsCard(
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(
                            Icons.info_outline_rounded,
                            color: colorScheme.primary,
                          ),
                          title: Text(
                            AppConstants.appName,
                            style: AppTextStyles.cardTitle(context),
                          ),
                          subtitle: Text(
                            'Version ${AppConstants.appVersion} · com.example.remind_me_there',
                            style: AppTextStyles.mutedCaption(context),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () {
                            showAboutDialog(
                              context: context,
                              applicationName: AppConstants.appName,
                              applicationVersion: AppConstants.appVersion,
                              applicationLegalese:
                                  'Location-based reminders built with Flutter.',
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: brightness == Brightness.dark
                          ? colorScheme.surfaceContainerLow
                          : colorScheme.surfaceContainer,
                      borderRadius: AppRadius.card,
                    ),
                    child: Text(
                      '${AppConstants.appName} v${AppConstants.appVersion}',
                      style: AppTextStyles.mutedCaption(context),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.padding});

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
