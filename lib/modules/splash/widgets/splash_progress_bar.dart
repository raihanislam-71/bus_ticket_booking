import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

/// Displays a rounded horizontal loading bar at the bottom of the splash screen.
class SplashProgressBar extends StatelessWidget {
  const SplashProgressBar({
    required this.progress,
    required this.width,
    super.key,
  });

  final double progress;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 6,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              color: AppColors.orange,
            ),
          ),
        ),
      ),
    );
  }
}
