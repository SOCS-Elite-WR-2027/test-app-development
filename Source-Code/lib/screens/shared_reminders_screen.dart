import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/shared_reminder.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/id_generator.dart';
import '../widgets/empty_state.dart';

enum _OwnershipFilter { all, ownedByMe, sharedWithMe }

/// Shared Reminders section with shareable invitations, ownership badges,
/// and status tracking (uses local Demo Mode since Firebase is not configured).
class SharedRemindersScreen extends StatefulWidget {
  const SharedRemindersScreen({super.key});

  @override
  State<SharedRemindersScreen> createState() => _SharedRemindersScreenState();
}

class _SharedRemindersScreenState extends State<SharedRemindersScreen> {
  _OwnershipFilter _filter = _OwnershipFilter.all;

  final List<SharedReminder> _items = [
    SharedReminder(
      id: 'sr-1',
      title: 'Pick up groceries & milk',
      locationName: 'Central Supermarket',
      ownerName: 'You',
      isOwnedByMe: true,
      sharedWith: const ['Maya', 'Alex'],
      inviteCode: 'RMT-4821',
      status: SharedReminderStatus.accepted,
      createdAt: DateTime(2026, 12, 28),
    ),
    SharedReminder(
      id: 'sr-2',
      title: 'Drop off house keys',
      locationName: 'Home',
      ownerName: 'Maya',
      isOwnedByMe: false,
      sharedWith: const ['You'],
      inviteCode: 'RMT-9104',
      status: SharedReminderStatus.pending,
      createdAt: DateTime(2026, 12, 28),
    ),
  ];

  Future<void> _copyInvite(SharedReminder item) async {
    final inviteText =
        'Join my RemindMeThere reminder "${item.title}" at ${item.locationName}. Invite code: ${item.inviteCode}';
    await Clipboard.setData(ClipboardData(text: inviteText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied invite (${item.inviteCode}) to clipboard.'),
      ),
    );
  }

  Future<void> _openInviteDialog() async {
    final created = await showDialog<SharedReminder>(
      context: context,
      builder: (dialogContext) => const _CreateInviteDialog(),
    );

    if (created == null || !mounted) return;
    setState(() => _items.insert(0, created));
    await _copyInvite(created);
  }

  void _updateStatus(SharedReminder item, SharedReminderStatus nextStatus) {
    setState(() {
      final index = _items.indexWhere((e) => e.id == item.id);
      if (index != -1) {
        _items[index] = item.copyWith(status: nextStatus);
      }
    });
  }

  Color _statusColor(SharedReminderStatus status) {
    switch (status) {
      case SharedReminderStatus.pending:
        return AppColors.warning;
      case SharedReminderStatus.accepted:
        return AppColors.primaryBlue;
      case SharedReminderStatus.completed:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    final filtered = _items.where((item) {
      switch (_filter) {
        case _OwnershipFilter.all:
          return true;
        case _OwnershipFilter.ownedByMe:
          return item.isOwnedByMe;
        case _OwnershipFilter.sharedWithMe:
          return !item.isOwnedByMe;
      }
    }).toList();

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        // Header card with Invite CTA
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.brandGradientDark
                : AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.floating(brightness),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(
                  Icons.group_add_rounded,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shared with family & friends',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Demo Mode · Shareable invite codes',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFFE0E7FF),
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: _openInviteDialog,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primaryBlue,
                ),
                child: const Text('Invite'),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Ownership filter chips
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            ChoiceChip(
              label: const Text('All'),
              selected: _filter == _OwnershipFilter.all,
              onSelected: (_) => setState(() => _filter = _OwnershipFilter.all),
            ),
            ChoiceChip(
              label: const Text('Owned by me'),
              selected: _filter == _OwnershipFilter.ownedByMe,
              onSelected: (_) =>
                  setState(() => _filter = _OwnershipFilter.ownedByMe),
            ),
            ChoiceChip(
              label: const Text('Shared with me'),
              selected: _filter == _OwnershipFilter.sharedWithMe,
              onSelected: (_) =>
                  setState(() => _filter = _OwnershipFilter.sharedWithMe),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        if (filtered.isEmpty)
          const EmptyState(
            icon: Icons.people_outline_rounded,
            title: 'No shared reminders yet',
            subtitle:
                'Tap Invite above to share a place reminder with family or friends.',
          )
        else
          ...filtered.map((item) {
            final statusColor = _statusColor(item.status);
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Container(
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
                        Expanded(
                          child: Text(
                            item.title,
                            style: AppTextStyles.cardTitle(context),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm + 2,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(
                              alpha: isDark ? 0.22 : 0.12,
                            ),
                            borderRadius: AppRadius.badge,
                          ),
                          child: Text(
                            item.status.label,
                            style: AppTextStyles.badgeLabel(statusColor)
                                .copyWith(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${item.locationName}  •  ${item.isOwnedByMe ? "Owner: You" : "Shared by ${item.ownerName}"}',
                      style: AppTextStyles.mutedCaption(context),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'With: ${item.sharedWith.join(", ")}  •  Code: ${item.inviteCode}',
                      style: AppTextStyles.mutedCaption(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _copyInvite(item),
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy Invite'),
                        ),
                        if (!item.isOwnedByMe &&
                            item.status == SharedReminderStatus.pending)
                          FilledButton.tonal(
                            onPressed: () => _updateStatus(
                              item,
                              SharedReminderStatus.accepted,
                            ),
                            child: const Text('Accept'),
                          ),
                        if (item.status != SharedReminderStatus.completed)
                          FilledButton.tonal(
                            onPressed: () => _updateStatus(
                              item,
                              SharedReminderStatus.completed,
                            ),
                            child: const Text('Mark Done'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _CreateInviteDialog extends StatefulWidget {
  const _CreateInviteDialog();

  @override
  State<_CreateInviteDialog> createState() => _CreateInviteDialogState();
}

class _CreateInviteDialogState extends State<_CreateInviteDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _recipientController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _recipientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: const Text('Invite to Shared Reminder'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Reminder Title',
                  hintText: 'e.g., Pick up birthday cake',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Title is required.' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'e.g., City Bakery',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Location is required.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _recipientController,
                decoration: const InputDecoration(
                  labelText: 'Family / Friend Name',
                  hintText: 'e.g., Jordan',
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Recipient name is required.'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final codeSuffix =
                (DateTime.now().millisecondsSinceEpoch % 9000 + 1000).toString();
            Navigator.of(context).pop(
              SharedReminder(
                id: IdGenerator.generate(),
                title: _titleController.text.trim(),
                locationName: _locationController.text.trim(),
                ownerName: 'You',
                isOwnedByMe: true,
                sharedWith: [_recipientController.text.trim()],
                inviteCode: 'RMT-$codeSuffix',
                status: SharedReminderStatus.pending,
                createdAt: DateTime.now(),
              ),
            );
          },
          child: const Text('Create & Copy Invite'),
        ),
      ],
    );
  }
}
