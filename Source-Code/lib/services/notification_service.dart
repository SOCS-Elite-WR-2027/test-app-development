import '../models/reminder.dart';

/// Abstraction for dispatching local reminder alerts.
abstract class NotificationService {
  Future<void> initialize();
  Future<void> showReminderAlert(Reminder reminder, {String? placeName});
}

/// Placeholder implementation until a notification plugin is configured.
class LogNotificationService implements NotificationService {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> showReminderAlert(Reminder reminder, {String? placeName}) async {
    // Hook into `flutter_local_notifications` or in-app banner alerts later.
  }
}
