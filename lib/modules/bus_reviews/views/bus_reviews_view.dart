import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/localization/app_translator.dart';
import '../controllers/bus_reviews_controller.dart';
import '../widgets/bus_review_card.dart';
import '../widgets/review_sort_chips.dart';
import '../widgets/review_summary_card.dart';

class BusReviewsView extends StatelessWidget {
  const BusReviewsView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BusReviewsController>(
      builder: (controller) => Scaffold(
        backgroundColor: AppTheme.scaffoldBg(context),
        appBar: AppBar(
          backgroundColor: AppTheme.scaffoldBg(context),
          surfaceTintColor: AppTheme.scaffoldBg(context),
          elevation: 0,
          centerTitle: true,
          toolbarHeight: 68,
          leading: IconButton(
            onPressed: Get.back,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: AppTheme.titleColor(context),
              size: 19,
            ),
            tooltip: 'Back',
          ),
          title: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'passenger_reviews'.tr,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.titleColor(context),
                ),
              ),
              Text(
                AppTranslator.text(controller.bus.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.mutedColor(context),
                ),
              ),
            ],
          ),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Column(
                children: [
                  ReviewSummaryCard(
                    rating: controller.averageRating,
                    reviewCount: controller.reviewCountLabel,
                    ratingPercentages: controller.ratingPercentages,
                  ),
                  const SizedBox(height: 16),
                  ReviewSortChips(
                    selectedSort: controller.selectedSort,
                    onSelect: controller.selectSort,
                  ),
                  const SizedBox(height: 16),
                  Expanded(child: _reviewList(controller)),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: controller.writeReview,
          backgroundColor: AppTheme.isDark(context)
              ? AppColors.blue
              : AppColors.navy,
          foregroundColor: AppColors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          icon: const Icon(Icons.edit_outlined, size: 19),
          label: Text(
            'write_review'.tr,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }

  Widget _reviewList(BusReviewsController controller) {
    return ListView.separated(
      padding: const EdgeInsets.only(bottom: 96),
      itemCount: controller.reviews.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) =>
          BusReviewCard(review: controller.reviews[index]),
    );
  }
}
