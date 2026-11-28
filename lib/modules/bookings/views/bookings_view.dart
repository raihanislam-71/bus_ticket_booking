import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../controllers/bookings_controller.dart';
import '../widgets/booked_ticket_card.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.scaffoldLight,
          surfaceTintColor: AppColors.scaffoldLight,
          elevation: 0,
          centerTitle: true,
          title: const Text(
            'My Bookings',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Refresh bookings',
              onPressed: controller.loadTickets,
              icon: const Icon(
                Icons.refresh_rounded,
                color: AppColors.deepNavy,
              ),
            ),
          ],
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _body(controller),
          ),
        ),
        bottomNavigationBar: HomeBottomNavBar(
          selectedIndex: 2,
          onSelect: controller.selectNavTab,
        ),
      ),
    );
  }

  Widget _body(BookingsController controller) {
    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.navy),
      );
    }
    if (controller.loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: AppColors.textMuted,
                size: 42,
              ),
              const SizedBox(height: 12),
              const Text(
                'Bookings could not be loaded.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.deepNavy),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: controller.loadTickets,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    if (controller.tickets.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.paleBlue,
                size: 52,
              ),
              SizedBox(height: 12),
              Text(
                'No bookings yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.deepNavy,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Your saved tickets will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      itemCount: controller.tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ticket = controller.tickets[index];
        return BookedTicketCard(
          ticket: ticket,
          onTap: () => controller.openTicket(ticket),
        );
      },
    );
  }
}
