import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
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
                      const SizedBox(height: 8),
                      _adminControls(context, c),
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

  Widget _busHeader(BuildContext context, SelectSeatsController c) {
    final Color titleColor = AppTheme.titleColor(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            AppTranslator.text(c.bus.name),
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
    );
  }

  Widget _adminControls(BuildContext context, SelectSeatsController c) {
    final int normalLast = c.seatsPerRow;
    final int extraLast = c.seatsPerRow + 1;
    final Color titleColor = AppTheme.titleColor(context);
    return Row(
      children: [
        Text(
          '${'seats_count'.tr}: ${c.totalSeats}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
        ),
        const SizedBox(width: 6),
        _btn(context, Icons.remove_rounded, c.removeRow),
        const SizedBox(width: 4),
        _btn(context, Icons.add_rounded, c.addRow),
        const Spacer(),
        Text(
          'col_label'.tr,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
        ),
        const SizedBox(width: 4),
        _pill(context, '3', c.seatsPerRow == 3, () => c.setSeatsPerRow(3)),
        const SizedBox(width: 4),
        _pill(context, '4', c.seatsPerRow == 4, () => c.setSeatsPerRow(4)),
        const SizedBox(width: 8),
        Text(
          'last_label'.tr,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: titleColor,
          ),
        ),
        const SizedBox(width: 4),
        _pill(
          context,
          '$normalLast',
          !c.hasExtraLastSeat,
          () => c.setExtraLastSeat(false),
        ),
        const SizedBox(width: 4),
        _pill(
          context,
          '$extraLast',
          c.hasExtraLastSeat,
          () => c.setExtraLastSeat(true),
        ),
      ],
    );
  }

  Widget _pill(
    BuildContext context,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    final bool isDark = AppTheme.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active
              ? (isDark ? AppColors.blue : AppColors.navy)
              : (isDark ? AppColors.cardDark : const Color(0xFFE4EEFC)),
          borderRadius: BorderRadius.circular(8),
          border: isDark && !active
              ? Border.all(color: AppColors.borderDark)
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.white : AppTheme.titleColor(context),
          ),
        ),
      ),
    );
  }

  Widget _btn(BuildContext context, IconData icon, VoidCallback onTap) {
    final bool isDark = AppTheme.isDark(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: isDark ? AppColors.blue : AppColors.navy,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.white, size: 16),
      ),
    );
  }
}
