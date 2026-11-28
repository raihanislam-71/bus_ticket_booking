import 'package:bus_ticket_booking/core/utils/app_navigation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  testWidgets(
    'returns to the existing home route without disposing its field',
    (tester) async {
      await tester.pumpWidget(
        GetMaterialApp(
          initialRoute: '/home',
          localizationsDelegates: const [
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          getPages: [
            GetPage(name: '/home', page: () => const _HomeProbe()),
            GetPage(name: '/ticket', page: () => const _TicketProbe()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final homeState = tester.state<_HomeProbeState>(find.byType(_HomeProbe));
      final searchController = homeState.searchController;

      Get.toNamed('/ticket');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Back to Home'));
      await tester.pumpAndSettle();

      expect(find.text('Home'), findsOneWidget);
      expect(
        tester.state<_HomeProbeState>(find.byType(_HomeProbe)),
        same(homeState),
      );
      expect(() => searchController.addListener(() {}), returnsNormally);
      expect(tester.takeException(), isNull);
    },
  );
}

class _HomeProbe extends StatefulWidget {
  const _HomeProbe();

  @override
  State<_HomeProbe> createState() => _HomeProbeState();
}

class _HomeProbeState extends State<_HomeProbe> {
  final TextEditingController searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          const Text('Home'),
          TextField(controller: searchController),
        ],
      ),
    );
  }
}

class _TicketProbe extends StatelessWidget {
  const _TicketProbe();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: TextButton(
        onPressed: AppNavigation.backToHome,
        child: const Text('Back to Home'),
      ),
    );
  }
}
