import 'package:bus_ticket_booking/core/models/booked_ticket.dart';
import 'package:bus_ticket_booking/core/utils/travel_date_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TravelDateHelper', () {
    test('formats display date with weekday and date', () {
      final date = DateTime(2026, 12, 10);
      expect(
        TravelDateHelper.formatDisplayDate(date, bangla: false),
        'Thu, 10 Dec 2026',
      );
    });

    test('enforces 15-day advance booking window', () {
      final now = DateTime(2026, 12, 8, 10, 0);
      expect(
        TravelDateHelper.isWithinBookingWindow(DateTime(2026, 12, 7), now: now),
        isFalse,
      );
      expect(
        TravelDateHelper.isWithinBookingWindow(DateTime(2026, 12, 8), now: now),
        isTrue,
      );
      expect(
        TravelDateHelper.isWithinBookingWindow(
          DateTime(2026, 12, 23),
          now: now,
        ),
        isTrue,
      );
      expect(
        TravelDateHelper.isWithinBookingWindow(
          DateTime(2026, 12, 24),
          now: now,
        ),
        isFalse,
      );
    });

    test('checks daily, every-2-days, and >15-day bus schedules', () {
      final now = DateTime(2026, 12, 8);
      final start = DateTime(2026, 12, 8);

      expect(
        TravelDateHelper.busRunsOnDate(
          targetDate: DateTime(2026, 12, 9),
          intervalDays: 1,
          now: now,
        ),
        isTrue,
      );
      expect(
        TravelDateHelper.busRunsOnDate(
          targetDate: DateTime(2026, 12, 9),
          intervalDays: 2,
          startDate: start,
          now: now,
        ),
        isFalse,
      );
      expect(
        TravelDateHelper.busRunsOnDate(
          targetDate: DateTime(2026, 12, 10),
          intervalDays: 2,
          startDate: start,
          now: now,
        ),
        isTrue,
      );
      expect(
        TravelDateHelper.busRunsOnDate(
          targetDate: DateTime(2026, 12, 10),
          intervalDays: 16,
          startDate: start,
          now: now,
        ),
        isFalse,
      );
    });

    test('detects ticket expiry after arrival time (same-day and overnight)', () {
      expect(
        TravelDateHelper.isTicketExpired(
          travelDate: '2026-12-10',
          departureTime: '6:00 PM',
          arrivalTime: '10:00 PM',
          fallbackDate: DateTime(2026, 12, 8),
          now: DateTime(2026, 12, 10, 21, 59),
        ),
        isFalse,
      );
      expect(
        TravelDateHelper.isTicketExpired(
          travelDate: '2026-12-10',
          departureTime: '6:00 PM',
          arrivalTime: '10:00 PM',
          fallbackDate: DateTime(2026, 12, 8),
          now: DateTime(2026, 12, 10, 22, 1),
        ),
        isTrue,
      );
      // Overnight bus: 10.00 PM -> 7.00 AM arrives on Dec 11 at 07:00
      expect(
        TravelDateHelper.isTicketExpired(
          travelDate: '2026-12-10',
          departureTime: '10.00 PM',
          arrivalTime: '7.00 AM',
          fallbackDate: DateTime(2026, 12, 8),
          now: DateTime(2026, 12, 11, 6, 59),
        ),
        isFalse,
      );
      expect(
        TravelDateHelper.isTicketExpired(
          travelDate: '2026-12-10',
          departureTime: '10.00 PM',
          arrivalTime: '7.00 AM',
          fallbackDate: DateTime(2026, 12, 8),
          now: DateTime(2026, 12, 11, 7, 1),
        ),
        isTrue,
      );
    });

    test('BookedTicket serializes travelDate and falls back for legacy data', () {
      final ticket = BookedTicket(
        bookingId: 'RB1',
        busName: 'Rai Bus',
        route: 'Dhaka → Cumilla',
        travelDate: '2026-12-10',
        departureTime: '6:00 PM',
        arrivalTime: '10:00 PM',
        seats: const [1, 2],
        totalAmount: 1100,
        currency: '৳',
        paymentMethod: 'bKash',
        createdAt: DateTime(2026, 12, 8),
      );
      final json = ticket.toJson();
      final restored = BookedTicket.fromJson(json);
      expect(restored.travelDate, '2026-12-10');

      final legacyJson = Map<String, dynamic>.from(json)..remove('travelDate');
      final legacyRestored = BookedTicket.fromJson(legacyJson);
      expect(legacyRestored.travelDate, '2026-12-08');
    });

    test('computes nextTripDate and advances after departure time passes', () {
      // Before departure on Dec 10: daily bus still shows Dec 10.
      expect(
        TravelDateHelper.nextTripDate(
          intervalDays: 1,
          departureTime: '08:00 AM',
          now: DateTime(2026, 12, 10, 7, 59),
        ),
        DateTime(2026, 12, 10),
      );
      // At/after departure on Dec 10: daily bus advances to Dec 11.
      expect(
        TravelDateHelper.nextTripDate(
          intervalDays: 1,
          departureTime: '08:00 AM',
          now: DateTime(2026, 12, 10, 8, 0),
        ),
        DateTime(2026, 12, 11),
      );
      // Every-3-days bus starting Dec 10: after departure on Dec 10 -> Dec 13.
      expect(
        TravelDateHelper.nextTripDate(
          intervalDays: 3,
          departureTime: '10:00 PM',
          startDate: DateTime(2026, 12, 10),
          now: DateTime(2026, 12, 10, 22, 5),
        ),
        DateTime(2026, 12, 13),
      );
      // Every-3-days bus starting Dec 13 checked on Dec 10 -> shows Dec 13.
      expect(
        TravelDateHelper.nextTripDate(
          intervalDays: 3,
          departureTime: '08:00 AM',
          startDate: DateTime(2026, 12, 13),
          now: DateTime(2026, 12, 10, 9, 0),
        ),
        DateTime(2026, 12, 13),
      );
    });
  });
}
