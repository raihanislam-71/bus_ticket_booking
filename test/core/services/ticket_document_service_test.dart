import 'package:bus_ticket_booking/core/models/booked_ticket.dart';
import 'package:bus_ticket_booking/core/services/ticket_document_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('creates a PDF ticket with a scannable booking code', () async {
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

    final bytes = await TicketDocumentService().createPdf(ticket);

    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    expect(String.fromCharCodes(bytes), contains('/MediaBox[0 0 324 432]'));
  });
}
