import 'package:flutter/material.dart';

import '../models/place.dart';
import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/constants.dart';
import '../utils/date_formatter.dart';
import '../utils/id_generator.dart';
import '../utils/validators.dart';
import '../widgets/reminder_actions.dart';

/// Complete, validated form screen for creating or editing a location reminder.
class AddEditReminderScreen extends StatefulWidget {
  const AddEditReminderScreen({
    super.key,
    required this.provider,
    this.existingReminder,
    this.initialDate,
  });

  final ReminderProvider provider;
  final Reminder? existingReminder;
  final DateTime? initialDate;

  @override
  State<AddEditReminderScreen> createState() => _AddEditReminderScreenState();
}

class _AddEditReminderScreenState extends State<AddEditReminderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  ReminderTrigger _trigger = ReminderTrigger.arrive;
  ReminderPriority _priority = ReminderPriority.medium;
  ReminderCategory _category = ReminderCategory.shopping;
  double _radiusMeters = AppConstants.defaultRadiusMeters;
  String? _selectedPlaceId;

  bool _submitted = false;
  bool _isSaving = false;

  static const _quickLocations = ['Home', 'Office', 'Supermarket', 'Gym'];

  bool get _isEditing => widget.existingReminder != null;

  @override
  void initState() {
    super.initState();
    _radiusMeters = widget.provider.settings.defaultRadiusMeters;
    if (widget.initialDate != null) {
      _selectedDate = DateTime(
        widget.initialDate!.year,
        widget.initialDate!.month,
        widget.initialDate!.day,
      );
    }
    final existing = widget.existingReminder;
    if (existing != null) {
      _titleController.text = existing.title;
      _descriptionController.text = existing.notes;
      _trigger = existing.trigger;
      _priority = existing.priority;
      _category = existing.category;
      _radiusMeters = existing.radiusMeters;
      _selectedPlaceId = existing.placeId;
      if (existing.scheduledAt != null) {
        final dt = existing.scheduledAt!;
        _selectedDate = DateTime(dt.year, dt.month, dt.day);
        _selectedTime = TimeOfDay(hour: dt.hour, minute: dt.minute);
      }
      final place = widget.provider.findPlaceById(existing.placeId);
      if (place != null) {
        _locationController.text = place.name;
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  void _selectLocationName(String name, {String? placeId}) {
    setState(() {
      _locationController.text = name;
      _selectedPlaceId = placeId;
    });
  }

  Color _priorityColor(ReminderPriority priority) {
    switch (priority) {
      case ReminderPriority.low:
        return AppColors.success;
      case ReminderPriority.medium:
        return AppColors.warning;
      case ReminderPriority.high:
        return AppColors.danger;
    }
  }

  Future<void> _handleSave() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);

    final formValid = _formKey.currentState?.validate() ?? false;
    final hasDate = _selectedDate != null;
    final hasTime = _selectedTime != null;
    final radiusError = Validators.radiusMeters(_radiusMeters);

    if (!formValid || !hasDate || !hasTime || radiusError != null) {
      return;
    }

    setState(() => _isSaving = true);

    final locationName = _locationController.text.trim();
    var placeId = _selectedPlaceId;

    if (placeId == null) {
      Place? existingPlace;
      for (final p in widget.provider.places) {
        if (p.name.toLowerCase() == locationName.toLowerCase()) {
          existingPlace = p;
          break;
        }
      }
      if (existingPlace != null) {
        placeId = existingPlace.id;
      } else {
        final newPlace = Place(
          id: IdGenerator.generate(),
          name: locationName,
          radiusMeters: widget.provider.settings.defaultRadiusMeters,
          createdAt: DateTime.now(),
        );
        await widget.provider.addPlace(newPlace);
        placeId = newPlace.id;
      }
    }

    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (_isEditing) {
      await widget.provider.updateReminder(
        widget.existingReminder!.copyWith(
          title: _titleController.text.trim(),
          notes: _descriptionController.text.trim(),
          placeId: placeId,
          radiusMeters: _radiusMeters,
          trigger: _trigger,
          priority: _priority,
          category: _category,
          scheduledAt: scheduledAt,
        ),
      );
    } else {
      await widget.provider.addReminder(
        Reminder(
          id: IdGenerator.generate(),
          title: _titleController.text.trim(),
          notes: _descriptionController.text.trim(),
          placeId: placeId,
          radiusMeters: _radiusMeters,
          trigger: _trigger,
          priority: _priority,
          category: _category,
          scheduledAt: scheduledAt,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isEditing ? 'Reminder updated.' : 'Reminder saved.'),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final savedPlaces = widget.provider.places;
    final dateError = _submitted && _selectedDate == null;
    final timeError = _submitted && _selectedTime == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Reminder' : 'New Reminder'),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Delete reminder',
              onPressed: () async {
                final deleted = await confirmAndDeleteReminder(
                  context,
                  widget.provider,
                  widget.existingReminder!,
                );
                if (deleted && context.mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Form(
            key: _formKey,
            autovalidateMode: _submitted
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            child: SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                // Task details card
                _FormSectionCard(
                  title: 'Task Details',
                  children: [
                    TextFormField(
                      controller: _titleController,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Task Title *',
                        hintText: 'e.g., Buy groceries',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return 'Task title is required.';
                        }
                        if (text.length < 3) {
                          return 'Enter at least 3 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    TextFormField(
                      controller: _descriptionController,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      maxLength: 300,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Add helpful notes or a checklist...',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_rounded),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Date & Time card
                _FormSectionCard(
                  title: 'Schedule',
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _PickerTile(
                            label: 'Date *',
                            value: _selectedDate == null
                                ? 'Select date'
                                : DateFormatter.formatShortDate(_selectedDate!),
                            icon: Icons.calendar_today_rounded,
                            hasError: dateError,
                            errorText: 'Date is required.',
                            onTap: _pickDate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _PickerTile(
                            label: 'Time *',
                            value: _selectedTime == null
                                ? 'Select time'
                                : _selectedTime!.format(context),
                            icon: Icons.access_time_rounded,
                            hasError: timeError,
                            errorText: 'Time is required.',
                            onTap: _pickTime,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Location & trigger card
                _FormSectionCard(
                  title: 'Location',
                  children: [
                    TextFormField(
                      controller: _locationController,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => _selectedPlaceId = null,
                      decoration: const InputDecoration(
                        labelText: 'Place / Location *',
                        hintText: 'e.g., Central Supermarket',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please select or enter a location.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ...savedPlaces.map(
                          (place) => ChoiceChip(
                            label: Text(place.name),
                            selected: _selectedPlaceId == place.id ||
                                _locationController.text.trim() == place.name,
                            onSelected: (_) => _selectLocationName(
                              place.name,
                              placeId: place.id,
                            ),
                          ),
                        ),
                        ..._quickLocations
                            .where(
                              (preset) => !savedPlaces.any(
                                (p) =>
                                    p.name.toLowerCase() ==
                                    preset.toLowerCase(),
                              ),
                            )
                            .map(
                              (preset) => ActionChip(
                                avatar: const Icon(Icons.add_location_alt_outlined, size: 16),
                                label: Text(preset),
                                onPressed: () => _selectLocationName(preset),
                              ),
                            ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Geofence Radius',
                          style: AppTextStyles.mutedCaption(context),
                        ),
                        Text(
                          '${_radiusMeters.toInt()} m',
                          style: AppTextStyles.badgeLabel(colorScheme.primary),
                        ),
                      ],
                    ),
                    Slider(
                      value: _radiusMeters.clamp(
                        AppConstants.minRadiusMeters,
                        AppConstants.maxRadiusMeters,
                      ),
                      min: AppConstants.minRadiusMeters,
                      max: AppConstants.maxRadiusMeters,
                      divisions: 39,
                      label: '${_radiusMeters.toInt()} m',
                      onChanged: (value) {
                        setState(() => _radiusMeters = value.roundToDouble());
                      },
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: AppConstants.radiusPresetsMeters.map((preset) {
                        return ChoiceChip(
                          label: Text('${preset.toInt()} m'),
                          selected: _radiusMeters == preset,
                          onSelected: (_) {
                            setState(() => _radiusMeters = preset);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Trigger when',
                      style: AppTextStyles.mutedCaption(context),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<ReminderTrigger>(
                        segments: const [
                          ButtonSegment(
                            value: ReminderTrigger.arrive,
                            icon: Icon(Icons.login_rounded),
                            label: Text('Arrive'),
                          ),
                          ButtonSegment(
                            value: ReminderTrigger.leave,
                            icon: Icon(Icons.logout_rounded),
                            label: Text('Leave'),
                          ),
                        ],
                        selected: {_trigger},
                        onSelectionChanged: (selection) {
                          setState(() => _trigger = selection.first);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Priority & category card
                _FormSectionCard(
                  title: 'Priority & Category',
                  children: [
                    Text('Priority', style: AppTextStyles.mutedCaption(context)),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: ReminderPriority.values.map((level) {
                        final isSelected = _priority == level;
                        final color = _priorityColor(level);
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: level != ReminderPriority.high
                                  ? AppSpacing.sm
                                  : 0,
                            ),
                            child: ChoiceChip(
                              label: SizedBox(
                                width: double.infinity,
                                child: Text(
                                  level.label,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: isSelected
                                        ? color
                                        : colorScheme.onSurfaceVariant,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: color.withValues(
                                alpha: isDark ? 0.25 : 0.14,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? color
                                    : colorScheme.outlineVariant,
                              ),
                              showCheckmark: false,
                              onSelected: (_) {
                                setState(() => _priority = level);
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Category', style: AppTextStyles.mutedCaption(context)),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: ReminderCategory.values.map((cat) {
                        final selected = _category == cat;
                        return ChoiceChip(
                          avatar: Icon(
                            cat.icon,
                            size: 16,
                            color: selected ? cat.color : colorScheme.onSurfaceVariant,
                          ),
                          label: Text(
                            cat.label,
                            style: TextStyle(
                              color: selected ? cat.color : null,
                              fontWeight: selected ? FontWeight.w700 : null,
                            ),
                          ),
                          selected: selected,
                          selectedColor: cat.color.withValues(
                            alpha: isDark ? 0.24 : 0.14,
                          ),
                          side: BorderSide(
                            color: selected ? cat.color : colorScheme.outlineVariant,
                          ),
                          showCheckmark: false,
                          onSelected: (_) {
                            setState(() => _category = cat);
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Save button
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? AppColors.brandGradientDark
                        : AppColors.brandGradient,
                    borderRadius: AppRadius.button,
                    boxShadow: AppShadows.floating(brightness),
                  ),
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _handleSave,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      disabledBackgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      minimumSize: const Size.fromHeight(52),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check_rounded, color: Colors.white),
                    label: Text(
                      _isEditing ? 'Update Reminder' : 'Save Reminder',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _FormSectionCard extends StatelessWidget {
  const _FormSectionCard({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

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
          Text(title, style: AppTextStyles.sectionTitle(context)),
          const SizedBox(height: AppSpacing.md),
          ...children,
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.hasError,
    required this.errorText,
    required this.onTap,
  });

  final String label;
  final String value;
  final IconData icon;
  final bool hasError;
  final String errorText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          borderRadius: AppRadius.input,
          onTap: onTap,
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(
                icon,
                size: 20,
                color: hasError ? colorScheme.error : colorScheme.primary,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.input,
                borderSide: BorderSide(
                  color: hasError
                      ? colorScheme.error
                      : colorScheme.outlineVariant,
                ),
              ),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.md),
            child: Text(
              errorText,
              style: TextStyle(
                color: colorScheme.error,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
