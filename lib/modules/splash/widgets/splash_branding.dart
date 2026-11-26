import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_text_styles.dart';
import '../models/splash_model.dart';

/// Displays the app logo, brand name, and tagline on the splash screen.
class SplashBranding extends StatelessWidget {
  const SplashBranding({
    required this.data,
    required this.logoWidth,
    required this.titleFontSize,
    required this.subtitleFontSize,
    super.key,
  });

  final SplashModel data;
  final double logoWidth;
  final double titleFontSize;
  final double subtitleFontSize;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          AppAssets.appLogo,
          width: logoWidth,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              data.firstTitle,
              style: AppTextStyles.brandTitle(fontSize: titleFontSize),
            ),
            Text(
              data.secondTitle,
              style: AppTextStyles.brandTitleAccent(fontSize: titleFontSize),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          data.tagline,
          textAlign: TextAlign.center,
          style: AppTextStyles.brandSubtitle(fontSize: subtitleFontSize),
        ),
      ],
    );
  }
}
