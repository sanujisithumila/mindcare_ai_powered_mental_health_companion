import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/notification_service.dart';

void main() {
  group('NotificationService inbox logic', () {
    test('Inbox filters today vs all correctly', () {
      final now = DateTime(2026, 3, 22, 12);
      final inbox = [
        {
          'id': 'n1',
          'title': 'Today one',
          'isRead': false,
          'createdAt': DateTime(2026, 3, 22, 9),
        },
        {
          'id': 'n2',
          'title': 'Yesterday',
          'isRead': false,
          'createdAt': DateTime(2026, 3, 21, 18),
        },
      ];

      final todayOnly = NotificationService.filterTodayInboxForTest(
        inbox: inbox,
        now: now,
      );

      expect(inbox.length, 2);
      expect(todayOnly.length, 1);
      expect(todayOnly.first['id'], 'n1');
    });

    test('Mark read updates unread count', () {
      final inbox = [
        {'id': 'n1', 'isRead': false, 'createdAt': DateTime(2026, 3, 22, 9)},
        {'id': 'n2', 'isRead': false, 'createdAt': DateTime(2026, 3, 22, 10)},
      ];

      final before = NotificationService.unreadCountForTest(inbox);
      final updated = NotificationService.markReadForTest(
        inbox: inbox,
        id: 'n1',
      );
      final after = NotificationService.unreadCountForTest(updated);

      expect(before, 2);
      expect(after, 1);
    });
  });
}
