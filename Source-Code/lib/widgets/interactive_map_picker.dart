import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Interactive map widget powered by `google_maps_flutter` (`GoogleMap`)
/// with a safe interactive preview canvas when live map tiles are disabled
/// (e.g., in widget tests or before an API key is configured).
class InteractiveMapPicker extends StatelessWidget {
  const InteractiveMapPicker({
    super.key,
    required this.currentLocation,
    this.selectedMarker,
    this.onLocationSelected,
    this.useLiveGoogleMap = false,
    this.height = 240,
  });

  final LatLng currentLocation;
  final LatLng? selectedMarker;
  final ValueChanged<LatLng>? onLocationSelected;
  final bool useLiveGoogleMap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    if (useLiveGoogleMap) {
      final markers = <Marker>{
        Marker(
          markerId: const MarkerId('current-location'),
          position: currentLocation,
          infoWindow: const InfoWindow(title: 'Current Location'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
        if (selectedMarker != null)
          Marker(
            markerId: const MarkerId('selected-reminder'),
            position: selectedMarker!,
            infoWindow: const InfoWindow(title: 'Reminder Location'),
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueViolet,
            ),
          ),
      };

      return ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: GoogleMap(
            initialCameraPosition: CameraPosition(
              target: selectedMarker ?? currentLocation,
              zoom: 14.5,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            markers: markers,
            onTap: onLocationSelected,
          ),
        ),
      );
    }

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppColors.subtleSurfaceGradient(brightness),
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) {
              if (onLocationSelected == null) return;
              final dx =
                  (details.localPosition.dx / constraints.maxWidth) - 0.5;
              final dy =
                  (details.localPosition.dy / constraints.maxHeight) - 0.5;
              final tapped = LatLng(
                currentLocation.latitude - (dy * 0.02),
                currentLocation.longitude + (dx * 0.02),
              );
              onLocationSelected!(tapped);
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Subtle radar rings
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.2),
                    ),
                  ),
                ),
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colorScheme.secondary.withValues(alpha: 0.1),
                    border: Border.all(
                      color: colorScheme.secondary.withValues(alpha: 0.3),
                    ),
                  ),
                ),
                // Current location dot
                Container(
                  width: 44,
                  height: 44,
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
                    size: 22,
                  ),
                ),
                // Selected reminder marker
                if (selectedMarker != null)
                  Positioned(
                    top: 32,
                    right: 48,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryPurple,
                            borderRadius: AppRadius.badge,
                          ),
                          child: const Text(
                            'Selected',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.location_on_rounded,
                          color: AppColors.secondaryPurple,
                          size: 34,
                        ),
                      ],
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
                      color: colorScheme.surface.withValues(alpha: 0.94),
                      borderRadius: AppRadius.badge,
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Text(
                      selectedMarker == null
                          ? 'Tap anywhere on map to place a marker'
                          : 'Marker: ${selectedMarker!.latitude.toStringAsFixed(4)}, ${selectedMarker!.longitude.toStringAsFixed(4)}',
                      style: AppTextStyles.mutedCaption(context),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
