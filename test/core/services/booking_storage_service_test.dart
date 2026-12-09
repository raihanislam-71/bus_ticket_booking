import 'dart:convert';

import 'package:bus_ticket_booking/core/models/booked_ticket.dart';
import 'package:bus_ticket_booking/core/services/booking_storage_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('saves and reloads a ticket from encrypted secure storage', () async {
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

  test('migrates legacy SharedPreferences tickets into secure storage', () async {
    final legacyTicket = BookedTicket(
      bookingId: 'RB999',
      busName: 'Rai Bus AC',
      route: 'Dhaka → Sylhet',
      travelDate: '2026-12-12',
      departureTime: '09:00 AM',
      arrivalTime: '03:00 PM',
      seats: [3],
      totalAmount: 900,
      currency: '৳',
      paymentMethod: 'nagad',
      createdAt: DateTime.utc(2026, 12, 10),
    );
    SharedPreferences.setMockInitialValues({
      'saved_booked_tickets': [jsonEncode(legacyTicket.toJson())],
    });

    final loaded = await BookingStorageService().getTickets();
    expect(loaded, hasLength(1));
    expect(loaded.single.bookingId, 'RB999');

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('saved_booked_tickets'), isNull);
  });
}
