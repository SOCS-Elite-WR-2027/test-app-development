import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../services/location_permission_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Displays clear Android/Web location permission status, explains why location
/// is needed, and safely handles denied & permanently denied states.
class LocationPermissionBanner extends StatelessWidget {
  const LocationPermissionBanner({
    super.key,
    required this.provider,
  });

  final ReminderProvider provider;

  Future<void> _showRationaleAndRequest(BuildContext context) async {
    final proceed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        icon: const Icon(
          Icons.my_location_rounded,
          color: AppColors.primaryBlue,
          size: 32,
        ),
        title: const Text('Why RemindMeThere needs location'),
        content: const Text(
          'RemindMeThere uses your device location to detect when you arrive at or leave your saved places—even when you are on the move—so your reminders trigger at the right moment.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Not now'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Allow Location'),
          ),
        ],
      ),
    );

    if (proceed != true) return;
    final result = await provider.requestLocationPermission();
    if (!context.mounted) return;

    if (result == LocationPermissionStatus.granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission granted.')),
      );
    } else if (result == LocationPermissionStatus.permanentlyDenied) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Permission permanently denied. Please enable it in App Settings.',
          ),
        ),
      );
    }
  }

  Future<void> _openSettings(BuildContext context) async {
    await provider.openLocationSettings();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Open Android App Settings > Permissions > Location to enable access.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = provider.locationPermissionStatus;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    late final Color accent;
    late final IconData icon;
    late final String title;
    late final String message;
    late final String? actionLabel;
    late final VoidCallback? onAction;

    switch (status) {
      case LocationPermissionStatus.granted:
        accent = AppColors.success;
        icon = Icons.gps_fixed_rounded;
        title = 'Location permission active';
        message =
            'Monitoring ${provider.places.length} saved place${provider.places.length == 1 ? '' : 's'} for Arrive/Leave alerts.';
        actionLabel = null;
        onAction = null;
      case LocationPermissionStatus.permanentlyDenied:
        accent = AppColors.danger;
        icon = Icons.location_disabled_rounded;
        title = 'Location permanently denied';
        message =
            'Location access was permanently denied. Enable it in Android App Settings so place reminders can trigger.';
        actionLabel = 'Open Settings';
        onAction = () => _openSettings(context);
      case LocationPermissionStatus.serviceDisabled:
        accent = AppColors.warning;
        icon = Icons.gps_off_rounded;
        title = 'Location services are off';
        message =
            'Turn on device GPS / Location services to receive Arrive and Leave reminders.';
        actionLabel = 'Open Settings';
        onAction = () => _openSettings(context);
      case LocationPermissionStatus.denied:
        accent = AppColors.warning;
        icon = Icons.location_searching_rounded;
        title = 'Location permission denied';
        message =
            'RemindMeThere needs location access to trigger reminders when you arrive at or leave saved places.';
        actionLabel = 'Enable';
        onAction = () => _showRationaleAndRequest(context);
      case LocationPermissionStatus.unknown:
        accent = AppColors.primaryBlue;
        icon = Icons.my_location_rounded;
        title = 'Enable location access';
        message =
            'Allow location so RemindMeThere can alert you when you reach or leave saved places.';
        actionLabel = 'Enable';
        onAction = () => _showRationaleAndRequest(context);
    }

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle(context)),
                const SizedBox(height: 2),
                Text(message, style: AppTextStyles.mutedCaption(context)),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.tonal(
                    onPressed: onAction,
                    child: Text(actionLabel),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
