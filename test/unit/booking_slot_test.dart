import 'package:flutter_test/flutter_test.dart';
import 'package:mindcare_ai_powered_mental_health_companion/services/booking_service.dart';

void main() {
  group('Booking slot logic', () {
    test('buildSlotId generates correct format', () {
      final id = BookingService.buildSlotIdForTest(
        counselorId: 'c123',
        sessionDate: DateTime(2026, 3, 22),
        sessionTime: '09:30 AM',
      );

      expect(id, 'c123_20260322_0930');
    });

    test('Slot conflict check returns true if slot taken', () {
      final conflict = BookingService.slotConflictExists(
        bookedSlots: {'09:30 AM', '10:30 AM'},
        candidateSlot: '09:30 AM',
      );
      expect(conflict, isTrue);
    });

    test('Slot conflict check returns false if slot free', () {
      final conflict = BookingService.slotConflictExists(
        bookedSlots: {'09:30 AM', '10:30 AM'},
        candidateSlot: '11:30 AM',
      );
      expect(conflict, isFalse);
    });
  });
}
