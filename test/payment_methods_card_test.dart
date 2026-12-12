import 'package:bus_ticket_booking/modules/payment/models/payment_method.dart';
import 'package:bus_ticket_booking/modules/payment/widgets/payment_methods_card.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Image, MaterialApp, Scaffold;

void main() {
  testWidgets('renders mobile banking logos from bundled assets', (
    tester,
  ) async {
    final methods = [
      PaymentMethodModel(id: 'bkash', name: 'bKash'),
      PaymentMethodModel(id: 'nagad', name: 'Nagad'),
      PaymentMethodModel(id: 'rocket', name: 'Rocket'),
      PaymentMethodModel(id: 'upay', name: 'Upay'),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PaymentMethodsCard(
            methods: methods,
            selectedMethod: null,
            onSelect: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsNWidgets(3));
    expect(find.byType(Image), findsOneWidget);
  });
}
