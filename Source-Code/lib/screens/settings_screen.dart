import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/constants.dart';

/// Tab for theme preferences, visual preview, and app defaults.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final settings = provider.settings;
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: brightness == Brightness.dark
                ? AppColors.brandGradientDark
                : AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.floating(brightness),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppConstants.appName,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.4,
                ),
              ),
              SizedBox(height: AppSpacing.xs),
              Text(
                'Blue, white & purple theme with adaptive light and dark modes.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.4,
                  color: Color(0xFFE0E7FF),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Appearance', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colorScheme.outlineVariant),
            boxShadow: AppShadows.card(brightness),
          ),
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
        const SizedBox(height: AppSpacing.xxl),
        Text('Defaults', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colorScheme.outlineVariant),
            boxShadow: AppShadows.card(brightness),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.xs,
            ),
            leading: Icon(Icons.radar_outlined, color: colorScheme.primary),
            title: Text(
              'Default trigger radius',
              style: AppTextStyles.cardTitle(context),
            ),
            trailing: Container(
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
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text(
          '${AppConstants.appName} v${AppConstants.appVersion}',
          style: AppTextStyles.mutedCaption(context),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
