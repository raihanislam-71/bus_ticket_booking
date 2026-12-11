import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../models/seat_model.dart';
import 'steering_wheel_painter.dart';

/// Top-down bus layout with uniform seat size & spacing across all rows.
/// Uses (seatsPerRow + 1) equal-width slots per row so the aisle equals 1 seat
/// width and a (seatsPerRow + 1)-seat last row fits with zero squishing.
class BusSeatLayout extends StatelessWidget {
  const BusSeatLayout({
    super.key,
    required this.seats,
    required this.seatsPerRow,
    required this.totalRowCount,
    required this.lastRowSeatCount,
    required this.onSeatTap,
  });

  final List<SeatModel> seats;
  final int seatsPerRow;
  final int totalRowCount;
  final int lastRowSeatCount;
  final ValueChanged<int> onSeatTap;

  int get _gridCols => seatsPerRow + 1;
  int get _aisleCol => seatsPerRow == 3 ? 1 : 2;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              _mirror(isLeft: true),
              _mirror(isLeft: false),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: _bodyDeco(context),
                child: Column(
                  children: [
                    _cockpit(context),
                    const SizedBox(height: 10),
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final slotWidth = (constraints.maxWidth - 4 * 8) / 5;
                          return Column(
                            children: List.generate(totalRowCount, (row) {
                              final isLast =
                                  lastRowSeatCount > 0 &&
                                  row == totalRowCount - 1;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: _buildRow(row, isLast, slotWidth),
                                ),
                              );
                            }),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 4),
                    _tailLights(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(int row, bool isLast, double slotWidth) {
    final base = row * seatsPerRow;
    final count = isLast ? lastRowSeatCount : seatsPerRow;
    final bool fillAisle = isLast && count == _gridCols;

    int seatIdx = 0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(_gridCols, (col) {
        final bool isAisle = !fillAisle && col == _aisleCol;
        final Widget child = (!isAisle && seatIdx < count)
            ? _seatTile(seats[base + seatIdx++])
            : const SizedBox.shrink();

        return Padding(
          padding: EdgeInsets.only(right: col < _gridCols - 1 ? 8 : 0),
          child: SizedBox(width: slotWidth, child: child),
        );
      }),
    );
  }

  Widget _seatTile(SeatModel seat) {
    final Color bg = switch (seat.status) {
      SeatStatus.available => const Color(0xFFE4EEFC),
      SeatStatus.selected => const Color(0xFFFFD8B0),
      SeatStatus.booked => const Color(0xFF9BE3A3),
      SeatStatus.bookedByMe => const Color(0xFFCBB2FE),
    };
    return InkWell(
      onTap: () => onSeatTap(seat.number),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: seat.status == SeatStatus.bookedByMe
              ? Border.all(color: const Color(0xFF7C3AED), width: 1.3)
              : null,
        ),
        child: Text(
          '${seat.number}',
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.deepNavy,
          ),
        ),
      ),
    );
  }

  BoxDecoration _bodyDeco(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return BoxDecoration(
      color: AppTheme.cardBg(context),
      borderRadius: BorderRadius.circular(34),
      border: Border.all(
        color: isDark ? AppColors.borderDark : const Color(0xFFD6E0EF),
        width: 2,
      ),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: AppColors.deepNavy.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
    );
  }

  Widget _mirror({required bool isLeft}) => Positioned(
    top: 32,
    left: isLeft ? -8 : null,
    right: isLeft ? null : -8,
    child: Container(
      width: 8,
      height: 24,
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? const Radius.circular(4) : Radius.zero,
          right: isLeft ? Radius.zero : const Radius.circular(4),
        ),
      ),
    ),
  );

  Widget _cockpit(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.scaffoldDark : const Color(0xFFEAF1FC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const SizedBox(width: 36),
          Container(
            width: 38,
            height: 8,
            decoration: BoxDecoration(
              color: isDark ? AppColors.borderDark : const Color(0xFFB7CAE6),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isDark ? AppColors.blue : AppColors.navy,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Center(
              child: CustomPaint(
                size: Size(22, 22),
                painter: SteeringWheelPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tailLights() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [_tail(), _tail()],
  );

  Widget _tail() => Container(
    width: 20,
    height: 6,
    decoration: BoxDecoration(
      color: const Color(0xFFE53935),
      borderRadius: BorderRadius.circular(4),
    ),
  );
}
