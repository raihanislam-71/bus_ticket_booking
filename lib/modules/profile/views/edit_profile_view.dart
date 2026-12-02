import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/utils/app_validators.dart';
import '../../../core/widgets/app_button.dart';
import '../controllers/profile_controller.dart';

/// Dedicated screen for editing the user's name and phone number.
class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final controller = Get.find<ProfileController>();
    _nameController = TextEditingController(text: controller.profile.name);
    _phoneController = TextEditingController(text: controller.profile.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = AppTheme.scaffoldBg(context);
    final Color cardColor = AppTheme.cardBg(context);
    final Color titleColor = AppTheme.titleColor(context);
    final Color borderColor = AppTheme.borderColor(context);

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
          'edit_profile'.tr,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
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
                color: cardColor,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: borderColor),
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProfileField(
                      controller: _nameController,
                      hintText: 'full_name'.tr,
                      prefixIcon: Icons.person_outline_rounded,
                      textColor: titleColor,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'enter_full_name'.tr;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _ProfileField(
                      controller: _phoneController,
                      hintText: 'phone_number'.tr,
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      maxLength: 11,
                      textColor: titleColor,
                      validator: AppValidators.validateBdPhone,
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      label: 'save_changes'.tr,
                      onPressed: _saveProfile,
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

  Future<void> _saveProfile() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await Get.find<ProfileController>().updateUserProfile(
      name: _nameController.text,
      phone: _phoneController.text,
    );
    Get.back<void>();
  }
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    required this.textColor,
    required this.validator,
    this.keyboardType = TextInputType.text,
    this.maxLength,
  });

  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Color textColor;
  final FormFieldValidator<String> validator;
  final TextInputType keyboardType;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final bool isDark = AppTheme.isDark(context);
    final Color mutedColor = AppTheme.mutedColor(context);
    final Color errorColor =
        isDark ? const Color(0xFFFF7B7B) : AppColors.dangerRed;
    final BorderSide defaultBorderSide = BorderSide(
      color: isDark ? AppColors.borderDark : const Color(0xFFD8E4FF),
      width: 1,
    );
    final List<TextInputFormatter> formatters = [
      if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
      if (keyboardType == TextInputType.phone)
        FilteringTextInputFormatter.digitsOnly,
    ];

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      inputFormatters: formatters.isNotEmpty ? formatters : null,
      style: TextStyle(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: AppTheme.scaffoldBg(context),
        hintText: hintText,
        hintStyle: TextStyle(color: mutedColor, fontSize: 15),
        prefixIcon: Icon(prefixIcon, color: textColor, size: 22),
        errorStyle: TextStyle(
          color: errorColor,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: defaultBorderSide,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: defaultBorderSide,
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
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
      ),
      validator: validator,
    );
  }
}
