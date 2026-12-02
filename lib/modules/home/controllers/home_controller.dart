import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/localization/app_translator.dart';
import '../../bookings/controllers/bookings_controller.dart';
import '../models/bus_model.dart';

/// Controller managing home screen state, search, and categorized bus lists.
class HomeController extends GetxController {
  late TextEditingController searchController;

  int selectedNavIndex = 0;
  String searchQuery = '';

  final List<BusModel> allBuses = const [
    BusModel(
      id: 'bus_1',
      name: 'Rai Bus Premier AC',
      route: 'Dhaka → Chittagong',
      departs: '08:00 AM',
      arrives: '02:30 PM',
      duration: '6h 30m',
      distance: '410 km',
      imagePath: AppAssets.splashBgImage,
      rating: 4.8,
      reviewsLabel: '(326 ratings)',
      price: 750,
      oldPrice: 900,
      currency: '৳',
      category: 'AC',
      boardingPoint: 'Dhaka – Gabtoli Bus Terminal',
      dropOffPoint: 'Chattogram – Dampara Bus Terminal',
      stops: ['Cumilla', 'Feni'],
    ),
    BusModel(
      id: 'bus_2',
      name: 'Rai Bus Royal AC',
      route: 'Dhaka → Cox\'s Bazar',
      departs: '09:30 PM',
      arrives: '06:00 AM',
      duration: '8h 30m',
      distance: '390 km',
      imagePath: AppAssets.homeBannerImage,
      rating: 4.9,
      reviewsLabel: '(214 ratings)',
      price: 950,
      oldPrice: 1150,
      currency: '৳',
      category: 'AC',
    ),
    BusModel(
      id: 'bus_3',
      name: 'Rai Bus Executive AC',
      route: 'Dhaka → Sylhet',
      departs: '10:00 AM',
      arrives: '04:00 PM',
      duration: '6h',
      distance: '245 km',
      imagePath: AppAssets.splashBgImage,
      rating: 4.7,
      reviewsLabel: '(180 ratings)',
      price: 850,
      oldPrice: 1000,
      currency: '৳',
      category: 'AC',
    ),
    BusModel(
      id: 'bus_4',
      name: 'Rai Bus Classic',
      route: 'Dhaka → Rajshahi',
      departs: '07:30 AM',
      arrives: '01:30 PM',
      duration: '6h',
      distance: '260 km',
      imagePath: AppAssets.splashBgImage,
      rating: 4.5,
      reviewsLabel: '(142 ratings)',
      price: 550,
      oldPrice: 650,
      currency: '৳',
      category: 'Non AC',
    ),
    BusModel(
      id: 'bus_5',
      name: 'Rai Bus Express',
      route: 'Dhaka → Khulna',
      departs: '08:30 AM',
      arrives: '02:00 PM',
      duration: '5h 30m',
      distance: '275 km',
      imagePath: AppAssets.homeBannerImage,
      rating: 4.4,
      reviewsLabel: '(118 ratings)',
      price: 480,
      currency: '৳',
      category: 'Non AC',
    ),
    BusModel(
      id: 'bus_6',
      name: 'Rai Bus Highway',
      route: 'Dhaka → Cumilla',
      departs: '11:00 AM',
      arrives: '01:45 PM',
      duration: '2h 45m',
      distance: '105 km',
      imagePath: AppAssets.splashBgImage,
      rating: 4.3,
      reviewsLabel: '(95 ratings)',
      price: 420,
      currency: '৳',
      category: 'Non AC',
    ),
    BusModel(
      id: 'bus_7',
      name: 'Rai Bus Sleeper',
      route: 'Dhaka → Chittagong',
      departs: '10:30 PM',
      arrives: '05:00 AM',
      duration: '6h 30m',
      distance: '410 km',
      imagePath: AppAssets.homeBannerImage,
      rating: 4.7,
      reviewsLabel: '(264 ratings)',
      price: 1250,
      oldPrice: 1450,
      currency: '৳',
      category: 'AC Sleeper',
      boardingPoint: 'Dhaka – Gabtoli Bus Terminal',
      dropOffPoint: 'Chattogram – Dampara Bus Terminal',
      stops: ['Cumilla', 'Feni'],
    ),
    BusModel(
      id: 'bus_8',
      name: 'Rai Bus Luxury Sleeper',
      route: 'Dhaka → Cox\'s Bazar',
      departs: '11:00 PM',
      arrives: '07:30 AM',
      duration: '8h 30m',
      distance: '390 km',
      imagePath: AppAssets.splashBgImage,
      rating: 4.9,
      reviewsLabel: '(310 ratings)',
      price: 1450,
      oldPrice: 1650,
      currency: '৳',
      category: 'AC Sleeper',
    ),
    BusModel(
      id: 'bus_9',
      name: 'Rai Bus Night Coach',
      route: 'Dhaka → Sylhet',
      departs: '11:30 PM',
      arrives: '05:30 AM',
      duration: '6h',
      distance: '245 km',
      imagePath: AppAssets.homeBannerImage,
      rating: 4.8,
      reviewsLabel: '(198 ratings)',
      price: 1350,
      currency: '৳',
      category: 'AC Sleeper',
    ),
  ];

  @override
  void onInit() {
    super.onInit();
    searchController = TextEditingController();
  }

  List<BusModel> get visibleBuses => _filterByQuery(allBuses);

  List<BusModel> busesByCategory(String category) {
    final categoryBuses = allBuses.where((bus) => bus.category == category);
    return _filterByQuery(categoryBuses);
  }

  List<BusModel> _filterByQuery(Iterable<BusModel> buses) {
    if (searchQuery.isEmpty) return buses.toList();
    final query = searchQuery.toLowerCase();
    return buses.where((bus) {
      final candidates = [
        bus.name,
        AppTranslator.text(bus.name),
        bus.route,
        AppTranslator.text(bus.route),
        bus.category,
        AppTranslator.text(bus.category),
      ];
      return candidates.any((text) => text.toLowerCase().contains(query));
    }).toList();
  }

  void onSearchChanged(String value) {
    searchQuery = value.trim();
    update();
  }

  void selectNavTab(int index) {
    if (index == 2 && Get.isRegistered<BookingsController>()) {
      Get.find<BookingsController>().loadTickets();
    }
    if (selectedNavIndex == index) return;
    selectedNavIndex = index;
    update();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }
}
