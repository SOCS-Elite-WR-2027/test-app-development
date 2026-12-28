import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/place_card.dart';

/// Map section displaying a geofence radar preview and saved places list.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final places = provider.places;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          height: 176,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: AppColors.subtleSurfaceGradient(brightness),
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: colorScheme.outlineVariant),
            boxShadow: AppShadows.card(brightness),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 136,
                height: 136,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.primary.withValues(alpha: 0.22),
                  ),
                ),
              ),
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.secondary.withValues(alpha: 0.12),
                  border: Border.all(
                    color: colorScheme.secondary.withValues(alpha: 0.35),
                  ),
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: brightness == Brightness.dark
                      ? AppColors.brandGradientDark
                      : AppColors.brandGradient,
                  boxShadow: AppShadows.floating(brightness),
                ),
                child: const Icon(
                  Icons.my_location_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              Positioned(
                bottom: AppSpacing.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.surface.withValues(alpha: 0.92),
                    borderRadius: AppRadius.badge,
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Text(
                    'Geofence Radar · ${places.length} saved places',
                    style: AppTextStyles.mutedCaption(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Saved Places', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        if (places.isEmpty)
          const EmptyState(
            icon: Icons.place_outlined,
            title: 'No saved places yet',
            subtitle: 'Saved places will appear here for Arrive/Leave reminders.',
          )
        else
          ...places.map(
            (place) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PlaceCard(
                place: place,
                reminderCount: provider.activeReminders
                    .where((r) => r.placeId == place.id)
                    .length,
              ),
            ),
          ),
      ],
    );
  }
}
