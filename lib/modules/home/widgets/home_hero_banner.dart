import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Top hero banner with Rai Bus header, notification button, and mountain bus art.
class HomeHeroBanner extends StatelessWidget {
  const HomeHeroBanner({
    super.key,
    required this.bannerHeight,
    required this.onNotificationTap,
  });

  final double bannerHeight;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: bannerHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            AppAssets.homeBannerImage,
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          _buildGradientOverlay(),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(),
                  const SizedBox(height: 22),
                  Text(
                    'Travel Far\nWith Rai Bus',
                    style: AppTextStyles.brandTitle(fontSize: 26).copyWith(
                      height: 1.18,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Rai ', style: AppTextStyles.brandTitle(fontSize: 24)),
            Text('Bus', style: AppTextStyles.brandTitleAccent(fontSize: 24)),
          ],
        ),
        InkWell(
          onTap: onNotificationTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Color(0xFF10316B),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppColors.white,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.45, 1.0],
          colors: [
            AppColors.deepNavy.withValues(alpha: 0.42),
            AppColors.deepNavy.withValues(alpha: 0.12),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
