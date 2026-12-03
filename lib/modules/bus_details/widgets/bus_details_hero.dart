import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/widgets/cloudinary_image.dart';

class BusDetailsHero extends StatelessWidget {
  const BusDetailsHero({
    super.key,
    required this.imagePath,
    required this.onBack,
  });

  final String imagePath;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 330,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppBusImage(imagePath: imagePath, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x4403183E), Colors.transparent],
                stops: [0, 0.6],
              ),
            ),
          ),
          Positioned(
            top: 8,
            left: 18,
            child: SafeArea(
              child: Material(
                color: AppTheme.cardBg(context),
                shape: CircleBorder(
                  side: AppTheme.isDark(context)
                      ? const BorderSide(color: AppColors.borderDark)
                      : BorderSide.none,
                ),
                child: IconButton(
                  onPressed: onBack,
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppTheme.titleColor(context),
                    size: 19,
                  ),
                  tooltip: 'Back',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
