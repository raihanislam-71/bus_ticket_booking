import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/widgets/location_text.dart';
import '../controllers/select_seats_controller.dart';
import '../widgets/bus_seat_layout.dart';
import '../widgets/seat_legend_row.dart';
import '../widgets/seat_summary_footer.dart';

/// Select Seats screen where users choose available bus seats.
class SelectSeatsView extends StatelessWidget {
  const SelectSeatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectSeatsController>(
      builder: (c) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.cardBg(context),
          surfaceTintColor: AppTheme.cardBg(context),
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.titleColor(context),
              size: 20,
            ),
          ),
          title: Text(
            'select_seats'.tr,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppTheme.titleColor(context),
            ),
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final bool isShort = constraints.maxHeight < 480;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _busHeader(context, c),
                      const SizedBox(height: 12),
                      const SeatLegendRow(),
                      const SizedBox(height: 12),
                      if (isShort)
                        Expanded(
                          child: SingleChildScrollView(
                            child: SizedBox(height: 390, child: _layout(c)),
                          ),
                        )
                      else
                        Expanded(child: _layout(c)),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
        bottomNavigationBar: SeatSummaryFooter(
          selectedSeatsLabel: c.selectedSeatsLabel,
          totalPriceLabel: c.formattedTotalPrice,
          onNextTap: c.proceedToPassengerDetails,
        ),
      ),
    );
  }

  Widget _layout(SelectSeatsController c) => BusSeatLayout(
    seats: c.seats,
    seatsPerRow: c.seatsPerRow,
    totalRowCount: c.totalRowCount,
    lastRowSeatCount: c.lastRowSeatCount,
    onSeatTap: c.toggleSeat,
  );

  Widget _busHeader(BuildContext context, SelectSeatsController c) {
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: LocationText(
                text: c.bus.route,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: titleColor,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              c.formattedUnitPrice,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${AppTranslator.text(c.bus.name)} • ${c.formattedTravelDate}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: mutedColor,
          ),
        ),
      ],
    );
  }
}
