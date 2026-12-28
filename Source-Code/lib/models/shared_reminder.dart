/// Acceptance/completion status of a shared reminder.
enum SharedReminderStatus {
  pending,
  accepted,
  completed;

  String get label {
    switch (this) {
      case SharedReminderStatus.pending:
        return 'Pending';
      case SharedReminderStatus.accepted:
        return 'Accepted';
      case SharedReminderStatus.completed:
        return 'Completed';
    }
  }
}

/// Collaborative location reminder shared with family or friends.
class SharedReminder {
  const SharedReminder({
    required this.id,
    required this.title,
    required this.locationName,
    required this.ownerName,
    required this.isOwnedByMe,
    required this.sharedWith,
    required this.inviteCode,
    this.status = SharedReminderStatus.pending,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String locationName;
  final String ownerName;
  final bool isOwnedByMe;
  final List<String> sharedWith;
  final String inviteCode;
  final SharedReminderStatus status;
  final DateTime createdAt;

  SharedReminder copyWith({
    SharedReminderStatus? status,
    List<String>? sharedWith,
  }) {
    return SharedReminder(
      id: id,
      title: title,
      locationName: locationName,
      ownerName: ownerName,
      isOwnedByMe: isOwnedByMe,
      sharedWith: sharedWith ?? this.sharedWith,
      inviteCode: inviteCode,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }
}
