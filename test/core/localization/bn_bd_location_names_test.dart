import 'package:bd_address_picker/bd_address_picker.dart';
import 'package:bus_ticket_booking/core/localization/bn_bd.dart';
import 'package:bus_ticket_booking/core/localization/bn_bd_location_names.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'includes every bundled division, district, and upazila translation',
    () {
      for (final division in BdAddressService.getDivisions()) {
        expect(bnBdLocationNames[division.nameEn], isNotNull);
        expect(bnBd[division.nameEn], bnBdLocationNames[division.nameEn]);

        for (final district in BdAddressService.getDistrictsByDivision(
          division.id,
        )) {
          expect(bnBdLocationNames[district.nameEn], isNotNull);
          expect(bnBd[district.nameEn], bnBdLocationNames[district.nameEn]);

          for (final upazila in BdAddressService.getUpazilasByDistrict(
            district.id,
          )) {
            expect(bnBdLocationNames[upazila.nameEn], isNotNull);
            expect(bnBd[upazila.nameEn], bnBdLocationNames[upazila.nameEn]);
          }
        }
      }
    },
  );
}
