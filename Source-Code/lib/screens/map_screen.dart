import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/place.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/id_generator.dart';
import '../widgets/empty_state.dart';
import '../widgets/interactive_map_picker.dart';
import '../widgets/location_permission_banner.dart';
import '../widgets/place_card.dart';

/// Map section displaying Google Maps / interactive radar, user's current
/// location, marker selection for reminder locations, and saved places.
class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    required this.provider,
    this.useLiveGoogleMap = false,
  });

  final ReminderProvider provider;
  final bool useLiveGoogleMap;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng? _selectedMarker;

  LatLng get _currentLatLng {
    final loc = widget.provider.currentLocation;
    if (loc != null) {
      return LatLng(loc.latitude, loc.longitude);
    }
    return const LatLng(12.97160, 77.59460);
  }

  Future<void> _saveSelectedMarkerAsPlace() async {
    final marker = _selectedMarker;
    if (marker == null) return;

    final nameController = TextEditingController();
    final savedName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        title: const Text('Save Reminder Location'),
        content: TextField(
          controller: nameController,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Place Name',
            hintText: 'e.g., Downtown Coffee',
            prefixIcon: Icon(Icons.place_outlined),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = nameController.text.trim();
              if (text.isNotEmpty) {
                Navigator.of(dialogContext).pop(text);
              }
            },
            child: const Text('Save Place'),
          ),
        ],
      ),
    );
    nameController.dispose();

    if (savedName == null || !mounted) return;
    await widget.provider.addPlace(
      Place(
        id: IdGenerator.generate(),
        name: savedName,
        label:
            '${marker.latitude.toStringAsFixed(4)}, ${marker.longitude.toStringAsFixed(4)}',
        latitude: marker.latitude,
        longitude: marker.longitude,
        radiusMeters: widget.provider.settings.defaultRadiusMeters,
        createdAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    setState(() => _selectedMarker = null);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved "$savedName" to your places.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final places = widget.provider.places;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        InteractiveMapPicker(
          currentLocation: _currentLatLng,
          selectedMarker: _selectedMarker,
          useLiveGoogleMap: widget.useLiveGoogleMap,
          onLocationSelected: (latLng) {
            setState(() => _selectedMarker = latLng);
          },
        ),
        if (_selectedMarker != null) ...[
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: _saveSelectedMarkerAsPlace,
            icon: const Icon(Icons.add_location_alt_rounded),
            label: Text(
              'Save Marker (${_selectedMarker!.latitude.toStringAsFixed(4)}, ${_selectedMarker!.longitude.toStringAsFixed(4)})',
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        LocationPermissionBanner(provider: widget.provider),
        const SizedBox(height: AppSpacing.lg),
        _CurrentLocationCard(provider: widget.provider),
        const SizedBox(height: AppSpacing.xxl),
        Text('Saved Places', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        if (places.isEmpty)
          const EmptyState(
            icon: Icons.place_outlined,
            title: 'No saved places yet',
            subtitle: 'Tap on the map above to drop a marker and save a place.',
          )
        else
          ...places.map(
            (place) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: PlaceCard(
                place: place,
                reminderCount: widget.provider.activeReminders
                    .where((r) => r.placeId == place.id)
                    .length,
              ),
            ),
          ),
      ],
    );
  }
}

class _CurrentLocationCard extends StatelessWidget {
  const _CurrentLocationCard({required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isLoading = provider.isFetchingLocation;
    final error = provider.locationError;
    final location = provider.currentLocation;

    return Container(
      padding: AppSpacing.cardPadding,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.pin_drop_rounded, color: colorScheme.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Current Location',
                  style: AppTextStyles.cardTitle(context),
                ),
              ),
              TextButton.icon(
                onPressed: isLoading ? null : provider.fetchCurrentLocation,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(location == null ? 'Get Location' : 'Refresh'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isLoading)
            const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: AppSpacing.md),
                Text('Fetching current address and coordinates...'),
              ],
            )
          else if (error != null)
            Row(
              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  color: AppColors.danger,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    error,
                    style: const TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            )
          else if (location != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  location.address,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Coordinates: ${location.formattedCoordinates}',
                  style: AppTextStyles.mutedCaption(context),
                ),
              ],
            )
          else
            Text(
              'Tap Get Location to fetch your current address and coordinates.',
              style: AppTextStyles.mutedCaption(context),
            ),
        ],
      ),
    );
  }
}
