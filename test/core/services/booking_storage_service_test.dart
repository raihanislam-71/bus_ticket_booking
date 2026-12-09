import 'package:bus_ticket_booking/core/models/booked_ticket.dart';
import 'package:bus_ticket_booking/core/services/booking_storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('saves and reloads a ticket from local storage', () async {
    final ticket = BookedTicket(
      bookingId: 'RB123',
      busName: 'Rai Bus Premium',
      route: 'Dhaka → Chittagong',
      travelDate: '2026-11-28',
      departureTime: '08:00 AM',
      arrivalTime: '02:30 PM',
      seats: [1, 2],
      totalAmount: 1500,
      currency: '৳',
      paymentMethod: 'bkash',
      createdAt: DateTime.utc(2026, 11, 28),
    );

    await BookingStorageService().saveTicket(ticket);
    final loadedTickets = await BookingStorageService().getTickets();

    expect(loadedTickets, hasLength(1));
    expect(loadedTickets.single.bookingId, ticket.bookingId);
    expect(loadedTickets.single.travelDate, ticket.travelDate);
    expect(loadedTickets.single.seats, ticket.seats);
    expect(loadedTickets.single.totalAmount, ticket.totalAmount);
  });
}
