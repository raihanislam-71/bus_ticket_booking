import 'dart:ui' show Locale;

import 'package:bd_address_picker/bd_address_picker.dart';
import 'package:bus_ticket_booking/core/constants/app_theme.dart';
import 'package:bus_ticket_booking/core/localization/app_translations.dart';
import 'package:bus_ticket_booking/modules/search_buses/bindings/search_buses_binding.dart';
import 'package:bus_ticket_booking/modules/search_buses/controllers/search_buses_controller.dart';
import 'package:bus_ticket_booking/modules/search_buses/models/location_suggestion.dart';
import 'package:bus_ticket_booking/modules/search_buses/views/search_buses_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart'
    show
        BottomSheet,
        DefaultMaterialLocalizations,
        DefaultWidgetsLocalizations,
        TextField;

void main() {
  setUp(Get.reset);
  tearDown(Get.reset);

  testWidgets('From and To suggest locations inline when the user types', (
    tester,
  ) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialBinding: SearchBusesBinding(),
        translations: AppTranslations(),
        locale: const Locale('en', 'US'),
        fallbackLocale: const Locale('en', 'US'),
        theme: AppTheme.lightTheme,
        localizationsDelegates: const [
          DefaultMaterialLocalizations.delegate,
          DefaultWidgetsLocalizations.delegate,
        ],
        home: const SearchBusesView(showBottomNav: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('One Way'), findsNothing);
    expect(find.text('Round Trip'), findsNothing);

    final fields = find.byType(TextField);
    expect(fields, findsNWidgets(2));
    final dateRowTop = tester.getTopLeft(find.text('Travel Date')).dy;
    await tester.tap(fields.first);
    await tester.pumpAndSettle();
    expect(find.text('Savar (সাভার)'), findsNothing);
    expect(find.byType(BottomSheet), findsNothing);

    await tester.enterText(fields.first, 'Savar');
    await tester.pumpAndSettle();
    expect(find.text('Savar (সাভার)'), findsOneWidget);
    expect(tester.getTopLeft(find.text('Travel Date')).dy, dateRowTop);
    await tester.tap(find.text('Savar (সাভার)'));
    await tester.pumpAndSettle();

    expect(Get.find<SearchBusesController>().fromCity, 'Savar');
    expect(find.byType(BottomSheet), findsNothing);

    await tester.enterText(fields.last, 'Dhaka');
    await tester.pumpAndSettle();
    expect(find.text('Dhaka (ঢাকা)'), findsWidgets);
    await tester.tap(find.text('Dhaka (ঢাকা)').first);
    await tester.pumpAndSettle();

    expect(Get.find<SearchBusesController>().toCity, 'Dhaka');
  });

  test('location suggestions include all Bangladesh administrative levels', () {
    final suggestions = LocationSuggestion.search('Dhaka');
    final divisions = BdAddressService.getDivisions();
    final districts = divisions
        .expand((division) => BdAddressService.getDistrictsByDivision(division.id))
        .toList();
    final upazilas = districts
        .expand((district) => BdAddressService.getUpazilasByDistrict(district.id))
        .toList();

    expect(suggestions.any((suggestion) => suggestion.level == 0), isTrue);
    expect(suggestions.any((suggestion) => suggestion.level == 1), isTrue);
    expect(suggestions.any((suggestion) => suggestion.level == 2), isTrue);
    expect(divisions, hasLength(8));
    expect(districts, hasLength(64));
    expect(upazilas.length, greaterThanOrEqualTo(495));
  });
}
