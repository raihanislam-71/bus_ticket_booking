import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/splash_controller.dart';
import '../widgets/splash_branding.dart';
import '../widgets/splash_progress_bar.dart';

/// Responsive splash screen view matching the Rai Bus visual design.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepNavy,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double width = constraints.maxWidth;
          final double height = constraints.maxHeight;
          final bool isWide = width >= 600;

          final double logoWidth =
              (isWide ? 220.0 : width * 0.52).clamp(150.0, 260.0).toDouble();
          final double titleSize =
              (isWide ? 42.0 : width * 0.105).clamp(30.0, 46.0).toDouble();
          final double subtitleSize =
              (isWide ? 18.0 : width * 0.045).clamp(14.0, 20.0).toDouble();
          final double barWidth =
              (isWide ? 200.0 : width * 0.38).clamp(120.0, 220.0).toDouble();

          return Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                AppAssets.splashBgImage,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
              _buildTopGradientOverlay(),
              SafeArea(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          SizedBox(height: height * 0.14),
                          GetBuilder<SplashController>(
                            builder: (controller) => SplashBranding(
                              data: controller.splashData,
                              logoWidth: logoWidth,
                              titleFontSize: titleSize,
                              subtitleFontSize: subtitleSize,
                            ),
                          ),
                          const Spacer(),
                          GetBuilder<SplashController>(
                            builder: (controller) => SplashProgressBar(
                              progress: controller.progress,
                              width: barWidth,
                            ),
                          ),
                          SizedBox(height: (height * 0.04).clamp(20, 44)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTopGradientOverlay() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0.0, 0.42, 0.65],
          colors: [
            AppColors.deepNavy.withValues(alpha: 0.92),
            AppColors.navy.withValues(alpha: 0.72),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}
