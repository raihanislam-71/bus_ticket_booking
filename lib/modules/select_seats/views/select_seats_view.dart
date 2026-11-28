import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/select_seats_controller.dart';
import '../widgets/bus_seat_layout.dart';
import '../widgets/seat_legend_row.dart';
import '../widgets/seat_summary_footer.dart';

/// Select Seats screen with admin controls for rows, columns, and last row.
class SelectSeatsView extends StatelessWidget {
  const SelectSeatsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SelectSeatsController>(
      builder: (c) => Scaffold(
        backgroundColor: AppColors.scaffoldLight,
        appBar: AppBar(
          backgroundColor: AppColors.white,
          surfaceTintColor: AppColors.white,
          elevation: 0.5,
          centerTitle: true,
          leading: IconButton(
            onPressed: Get.back,
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppColors.deepNavy,
              size: 20,
            ),
          ),
          title: const Text(
            'Select Seats',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.deepNavy,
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
                      _busHeader(c),
                      const SizedBox(height: 8),
                      _adminControls(c),
                      const SizedBox(height: 8),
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

  Widget _busHeader(SelectSeatsController c) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Expanded(
        child: Text(
          c.bus.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.deepNavy,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Text(
        c.formattedUnitPrice,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w800,
          color: AppColors.deepNavy,
        ),
      ),
    ],
  );

  Widget _adminControls(SelectSeatsController c) {
    final int normalLast = c.seatsPerRow;
    final int extraLast = c.seatsPerRow + 1;
    return Row(
      children: [
        Text(
          'Seats: ${c.totalSeats}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(width: 6),
        _btn(Icons.remove_rounded, c.removeRow),
        const SizedBox(width: 4),
        _btn(Icons.add_rounded, c.addRow),
        const Spacer(),
        const Text(
          'Col:',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(width: 4),
        _pill('3', c.seatsPerRow == 3, () => c.setSeatsPerRow(3)),
        const SizedBox(width: 4),
        _pill('4', c.seatsPerRow == 4, () => c.setSeatsPerRow(4)),
        const SizedBox(width: 8),
        const Text(
          'Last:',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: AppColors.deepNavy,
          ),
        ),
        const SizedBox(width: 4),
        _pill(
          '$normalLast',
          !c.hasExtraLastSeat,
          () => c.setExtraLastSeat(false),
        ),
        const SizedBox(width: 4),
        _pill('$extraLast', c.hasExtraLastSeat, () => c.setExtraLastSeat(true)),
      ],
    );
  }

  Widget _pill(String label, bool active, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 28,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppColors.navy : const Color(0xFFE4EEFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: active ? AppColors.white : AppColors.deepNavy,
        ),
      ),
    ),
  );

  Widget _btn(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: AppColors.white, size: 16),
    ),
  );
}
