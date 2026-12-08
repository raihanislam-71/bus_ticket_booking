import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/app_settings_service.dart';
import '../../../core/widgets/app_button.dart';
import '../../profile/controllers/profile_controller.dart';
import '../controllers/bus_reviews_controller.dart';

/// Screen for submitting a new passenger review with tap/slide star rating.
class WriteReviewView extends StatefulWidget {
  const WriteReviewView({super.key});

  @override
  State<WriteReviewView> createState() => _WriteReviewViewState();
}

class _WriteReviewViewState extends State<WriteReviewView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  final TextEditingController _commentController = TextEditingController();
  int _selectedRating = 5;

  @override
  void initState() {
    super.initState();
    final authName = FirebaseAuth.instance.currentUser?.displayName?.trim() ?? '';
    _nameController = TextEditingController(text: authName);
    _loadCurrentUserName();
  }

  Future<void> _loadCurrentUserName() async {
    if (Get.isRegistered<ProfileController>()) {
      final profileController = Get.find<ProfileController>();
      await profileController.loadSettings();
      final name = profileController.profile.name.trim();
      if (mounted && name.isNotEmpty && _nameController.text.trim().isEmpty) {
        _nameController.text = name;
      } else if (mounted &&
          name.isNotEmpty &&
          name != AppSettingsService.defaultName) {
        _nameController.text = name;
      }
      return;
    }
    final saved = await AppSettingsService().getUserProfile();
    if (mounted && saved.name.trim().isNotEmpty) {
      _nameController.text = saved.name.trim();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  void _updateRatingFromPosition(double localDx, double totalWidth) {
    if (totalWidth <= 0) return;
    final int nextRating = ((localDx / totalWidth) * 5).ceil().clamp(1, 5);
    if (nextRating != _selectedRating) {
      setState(() => _selectedRating = nextRating);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Get.find<BusReviewsController>().addReview(
      name: _nameController.text,
      rating: _selectedRating,
      comment: _commentController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color errorColor =
        isDark ? const Color(0xFFFF7B7B) : AppColors.dangerRed;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        surfaceTintColor: bgColor,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: Get.back<void>,
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: titleColor,
            size: 20,
          ),
        ),
        title: Text(
          'write_review'.tr,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardBg(context),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.borderColor(context)),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'your_rating'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStarSelector(),
                    const SizedBox(height: 22),
                    TextFormField(
                      controller: _nameController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: TextStyle(color: titleColor, fontSize: 15),
                      decoration: _inputDecoration(
                        context: context,
                        hintText: 'full_name'.tr,
                        errorColor: errorColor,
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'enter_full_name'.tr
                              : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _commentController,
                      maxLines: 4,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: TextStyle(color: titleColor, fontSize: 15),
                      decoration: _inputDecoration(
                        context: context,
                        hintText: 'write_review_hint'.tr,
                        errorColor: errorColor,
                      ),
                      validator: (value) =>
                          (value == null || value.trim().isEmpty)
                              ? 'enter_review_error'.tr
                              : null,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'submit_review'.tr,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStarSelector() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth.clamp(200.0, 280.0);
        return Center(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (details) =>
                _updateRatingFromPosition(details.localPosition.dx, width),
            onHorizontalDragUpdate: (details) =>
                _updateRatingFromPosition(details.localPosition.dx, width),
            child: SizedBox(
              width: width,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(5, (index) {
                  final star = index + 1;
                  final selected = star <= _selectedRating;
                  return Icon(
                    selected ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: AppColors.orange,
                    size: 42,
                  );
                }),
              ),
            ),
          ),
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    required BuildContext context,
    required String hintText,
    required Color errorColor,
    IconData? prefixIcon,
  }) {
    final bool isDark = AppTheme.isDark(context);
    final BorderSide defaultBorder = BorderSide(
      color: isDark ? AppColors.borderDark : const Color(0xFFD8E4FF),
    );
    return InputDecoration(
      filled: true,
      fillColor: AppTheme.scaffoldBg(context),
      hintText: hintText,
      hintStyle: TextStyle(color: AppTheme.mutedColor(context), fontSize: 15),
      prefixIcon: prefixIcon == null
          ? null
          : Icon(prefixIcon, color: AppTheme.titleColor(context), size: 22),
      errorStyle: TextStyle(color: errorColor, fontSize: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: defaultBorder,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: defaultBorder,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: isDark ? AppColors.paleBlue : AppColors.blue,
          width: 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: errorColor, width: 1.2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: errorColor, width: 1.4),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}
