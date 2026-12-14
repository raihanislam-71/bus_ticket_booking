import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:bus_ticket_booking/app.dart';
import 'package:bus_ticket_booking/core/localization/app_translations.dart';
import 'package:bus_ticket_booking/core/models/booked_ticket.dart';
import 'package:bus_ticket_booking/modules/bookings/widgets/booked_ticket_card.dart';

void main() {
  testWidgets('BookedTicketCard renders booking ID, route, seats, price, and schedule', (
    tester,
  ) async {
    final ticket = BookedTicket(
      bookingId: 'RB1797190761983000',
      busName: 'Rai Bus Sleeper',
      route: 'Chattogram → Dhaka',
      travelDate: '2026-12-15',
      departureTime: '2:00 PM',
      arrivalTime: '11:30 PM',
      seats: const [5],
      totalAmount: 1200,
      currency: '৳',
      paymentMethod: 'bKash',
      createdAt: DateTime(2026, 12, 14),
    );

    await tester.pumpWidget(
      GetMaterialApp(
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        home: Scaffold(
          body: BookedTicketCard(
            ticket: ticket,
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('RB1797190761983000'), findsOneWidget);
    expect(find.text('Chattogram → Dhaka'), findsOneWidget);
    expect(find.text('Rai Bus Sleeper'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('৳ 1,200'), findsOneWidget);
    expect(find.text('2:00 PM • 11:30 PM'), findsOneWidget);
  });

  testWidgets('BusTicketApp.mobileFrameBuilder constrains desktop viewport to maxWidth 520', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      GetMaterialApp(
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        builder: BusTicketApp.mobileFrameBuilder,
        home: Scaffold(
          appBar: AppBar(title: const Text('Select Seats')),
          body: const SizedBox.expand(),
          bottomNavigationBar: const SizedBox(height: 60),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scaffoldSize = tester.getSize(find.byType(Scaffold).first);
    expect(scaffoldSize.width, 520.0);
    final appBarSize = tester.getSize(find.byType(AppBar).first);
    expect(appBarSize.width, 520.0);
  });
}
