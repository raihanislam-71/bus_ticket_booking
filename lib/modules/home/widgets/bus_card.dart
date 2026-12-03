import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../../../core/widgets/cloudinary_image.dart';
import '../models/bus_model.dart';

class BusCard extends StatelessWidget {
  const BusCard({
    super.key,
    required this.bus,
    required this.onTap,
    this.width,
  });

  final BusModel bus;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color cardColor = isDark ? AppColors.cardDark : AppColors.white;

    return SizedBox(
      width: width,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.deepNavy.withValues(alpha: isDark ? 0.2 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: AppBusImage(
                  imagePath: bus.imagePath,
                  width: 108,
                  height: 146,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      AppTranslator.text(bus.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.titleColor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppTranslator.text(bus.route),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.titleColor(context),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildScheduleRow(context),
                    const SizedBox(height: 8),
                    _buildRatingRow(context),
                    const SizedBox(height: 6),
                    _buildPriceRow(context),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScheduleRow(BuildContext context) => Row(
    children: [
      Expanded(child: _scheduleItem(context, 'departs'.tr, bus.departs)),
      _verticalDivider(context),
      Expanded(child: _scheduleItem(context, 'arrives'.tr, bus.arrives)),
      _verticalDivider(context),
      Expanded(
        child: _scheduleItem(
          context,
          'distance'.tr,
          AppTranslator.text(bus.distance),
        ),
      ),
    ],
  );

  Widget _scheduleItem(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w500,
            color: AppTheme.mutedColor(context),
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.titleColor(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider(BuildContext context) => Container(
    width: 1,
    height: 24,
    margin: const EdgeInsets.symmetric(horizontal: 6),
    color: AppTheme.borderColor(context),
  );

  Widget _buildRatingRow(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.star_rounded, color: AppColors.orange, size: 17),
        const SizedBox(width: 4),
        Text(
          '${bus.rating}',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.titleColor(context),
          ),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            AppTranslator.text(bus.reviewsLabel),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppTheme.mutedColor(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPriceRow(BuildContext context) {
    final oldPrice = bus.formattedOldPrice;
    return Row(
      children: [
        Text(
          bus.formattedPrice,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTheme.titleColor(context),
          ),
        ),
        if (oldPrice != null) ...[
          const SizedBox(width: 8),
          Text(
            oldPrice,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: AppTheme.mutedColor(context),
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}
