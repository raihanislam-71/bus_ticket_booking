import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/models/booked_ticket.dart';
import '../../home/widgets/home_bottom_nav_bar.dart';
import '../controllers/bookings_controller.dart';
import '../widgets/booked_ticket_card.dart';

class BookingsView extends StatelessWidget {
  const BookingsView({
    super.key,
    this.showBottomNav = true,
    this.onBackTap,
  });

  final bool showBottomNav;
  final VoidCallback? onBackTap;

  @override
  Widget build(BuildContext context) {
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color titleColor = AppTheme.titleColor(context);

    return GetBuilder<BookingsController>(
      builder: (controller) => Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          backgroundColor: bgColor,
          surfaceTintColor: bgColor,
          elevation: 0,
          centerTitle: true,
          leading: IconButton(
            onPressed: onBackTap ?? Get.back<void>,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: titleColor,
              size: 20,
            ),
          ),
          title: Text(
            'my_bookings'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: titleColor,
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _body(context, controller),
          ),
        ),
        bottomNavigationBar: showBottomNav
            ? HomeBottomNavBar(
                selectedIndex: 2,
                onSelect: controller.selectNavTab,
              )
            : null,
      ),
    );
  }

  Widget _body(BuildContext context, BookingsController controller) {
    if (controller.isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppTheme.iconColor(context)),
      );
    }

    return RefreshIndicator(
      color: AppColors.orange,
      onRefresh: controller.loadTickets,
      child: _buildScrollableContent(context, controller),
    );
  }

  Widget _buildScrollableContent(
    BuildContext context,
    BookingsController controller,
  ) {
    if (controller.loadError != null) {
      return _emptyOrErrorScrollable(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              color: AppTheme.mutedColor(context),
              size: 42,
            ),
            const SizedBox(height: 12),
            Text(
              'bookings_load_error'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.titleColor(context)),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: controller.loadTickets,
              child: Text('try_again'.tr),
            ),
          ],
        ),
      );
    }

    if (controller.tickets.isEmpty) {
      return _emptyOrErrorScrollable(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              color: AppColors.paleBlue,
              size: 52,
            ),
            const SizedBox(height: 12),
            Text(
              'no_bookings'.tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppTheme.titleColor(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'no_bookings_sub'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.mutedColor(context)),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      itemCount: controller.tickets.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final ticket = controller.tickets[index];
        return BookedTicketCard(
          ticket: ticket,
          onTap: () => controller.openTicket(ticket),
          onLongPress: () => _confirmDelete(context, controller, ticket),
        );
      },
    );
  }

  Widget _emptyOrErrorScrollable({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: child,
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    BookingsController controller,
    BookedTicket ticket,
  ) {
    final bool isDark = AppTheme.isDark(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: isDark ? AppColors.cardDark : AppColors.white,
        title: Text(
          'delete_booking'.tr,
          style: TextStyle(color: AppTheme.titleColor(context)),
        ),
        content: Text(
          'delete_booking_confirm'.trParams({'id': ticket.bookingId}),
          style: TextStyle(color: AppTheme.mutedColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('cancel'.tr),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.dangerRed),
            onPressed: () {
              Navigator.of(dialogContext).pop();
              controller.deleteTicket(ticket);
            },
            child: Text('delete'.tr),
          ),
        ],
      ),
    );
  }
}
