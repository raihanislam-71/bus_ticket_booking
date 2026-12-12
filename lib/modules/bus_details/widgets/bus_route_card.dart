import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/widgets/location_text.dart';
import '../../home/models/bus_model.dart';

class BusRouteCard extends StatelessWidget {
  const BusRouteCard({
    super.key,
    required this.bus,
    required this.origin,
    required this.destination,
  });

  final BusModel bus;
  final String origin;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final Color borderColor = AppTheme.borderColor(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.cardBg(context),
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppTheme.iconColor(context),
                size: 21,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _place(context, origin, CrossAxisAlignment.start),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: AppTheme.mutedColor(context),
                  size: 20,
                ),
              ),
              Expanded(
                child: _place(context, destination, CrossAxisAlignment.end),
              ),
            ],
          ),
          Divider(height: 24, color: borderColor),
          Row(
            children: [
              Expanded(
                child: _timePoint(
                  context,
                  'departs'.tr,
                  bus.departs,
                  Alignment.centerLeft,
                ),
              ),
              Expanded(child: _duration(context)),
              Expanded(
                child: _timePoint(
                  context,
                  'arrives'.tr,
                  bus.arrives,
                  Alignment.centerRight,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _place(
    BuildContext context,
    String city,
    CrossAxisAlignment alignment,
  ) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        LocationText(
          text: city,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w700,
            color: AppTheme.titleColor(context),
          ),
        ),
      ],
    );
  }

  Widget _timePoint(
    BuildContext context,
    String label,
    String time,
    Alignment alignment,
  ) {
    return Column(
      crossAxisAlignment: alignment == Alignment.centerRight
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          time,
          maxLines: 1,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.titleColor(context),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: AppTheme.mutedColor(context)),
        ),
      ],
    );
  }

  Widget _duration(BuildContext context) {
    return Column(
      children: [
        Text(
          bus.duration,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.titleColor(context),
          ),
        ),
        const SizedBox(height: 5),
        _journeyDivider(context),
        const SizedBox(height: 3),
        Text(
          AppTranslator.text(bus.distance),
          style: TextStyle(fontSize: 11, color: AppTheme.mutedColor(context)),
        ),
      ],
    );
  }

  Widget _journeyDivider(BuildContext context) {
    final Color lineColor = AppTheme.borderColor(context);
    return Row(
      children: [
        Expanded(child: Divider(height: 1, thickness: 1, color: lineColor)),
        Container(
          width: 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: const BoxDecoration(
            color: AppColors.paleBlue,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(child: Divider(height: 1, thickness: 1, color: lineColor)),
      ],
    );
  }
}
