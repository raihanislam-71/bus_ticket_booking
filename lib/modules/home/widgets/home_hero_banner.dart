import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';

/// Top hero banner with mountain bus art and headline below the SliverAppBar.
class HomeHeroBanner extends StatelessWidget {
  const HomeHeroBanner({
    super.key,
    required this.bannerHeight,
  });

  final double bannerHeight;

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
              padding: const EdgeInsets.fromLTRB(20, 74, 20, 10),
              child: Text(
                'Travel Far\nWith Rai Bus',
                style: AppTextStyles.brandTitle(fontSize: 26).copyWith(
                  height: 1.18,
                  letterSpacing: 0.2,
                ),
              ),
            ),
          ),
        ],
      ),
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
            AppColors.deepNavy.withValues(alpha: 0.48),
            AppColors.deepNavy.withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
