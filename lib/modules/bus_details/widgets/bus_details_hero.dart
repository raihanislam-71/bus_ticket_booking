import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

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
          Image.asset(imagePath, fit: BoxFit.cover),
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
                color: AppColors.white,
                shape: const CircleBorder(),
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: AppColors.deepNavy,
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
