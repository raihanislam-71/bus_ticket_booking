import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';

class SuccessIconAnimation extends StatefulWidget {
  const SuccessIconAnimation({super.key});

  @override
  State<SuccessIconAnimation> createState() => _SuccessIconAnimationState();
}

class _SuccessIconAnimationState extends State<SuccessIconAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    if (MediaQuery.of(context).disableAnimations) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 112,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(top: 20, left: 18, child: _ConfettiMark(0xFFFF7043)),
          const Positioned(top: 58, left: 7, child: _ConfettiMark(0xFFFFB02E)),
          const Positioned(top: 91, left: 29, child: _ConfettiMark(0xFFFF7043)),
          const Positioned(
            top: 20,
            right: 17,
            child: _ConfettiMark(0xFF35B75A),
          ),
          const Positioned(top: 62, right: 5, child: _ConfettiMark(0xFFFFC857)),
          const Positioned(
            top: 98,
            right: 27,
            child: _ConfettiMark(0xFF8ACAD4),
          ),
          ScaleTransition(
            scale: _scale,
            child: Container(
              width: 84,
              height: 84,
              decoration: const BoxDecoration(
                color: AppColors.successGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 46,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfettiMark extends StatelessWidget {
  const _ConfettiMark(this.color);

  final int color;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: -0.7,
    child: Container(
      width: 7,
      height: 4,
      decoration: BoxDecoration(
        color: Color(color),
        borderRadius: BorderRadius.circular(2),
      ),
    ),
  );
}
