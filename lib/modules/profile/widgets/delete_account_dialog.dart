import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/profile_controller.dart';

/// Shows password-verified confirmation dialog to permanently delete account.
void showDeleteAccountConfirmDialog(
  BuildContext context,
  ProfileController controller,
) {
  showDialog<void>(
    context: context,
    builder: (_) => _DeleteAccountPasswordDialog(controller: controller),
  );
}

class _DeleteAccountPasswordDialog extends StatefulWidget {
  const _DeleteAccountPasswordDialog({required this.controller});

  final ProfileController controller;

  @override
  State<_DeleteAccountPasswordDialog> createState() =>
      _DeleteAccountPasswordDialogState();
}

class _DeleteAccountPasswordDialogState
    extends State<_DeleteAccountPasswordDialog> {
  final TextEditingController _passwordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('delete_account'.tr),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('delete_account_confirm'.tr),
            const SizedBox(height: 10),
            Text('confirm_password_to_delete'.tr),
            const SizedBox(height: 12),
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              validator: (val) =>
                  (val == null || val.isEmpty) ? 'password'.tr : null,
              decoration: InputDecoration(
                hintText: 'password'.tr,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('cancel'.tr),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.dangerRed),
          onPressed: () {
            if (!(_formKey.currentState?.validate() ?? false)) return;
            final password = _passwordController.text;
            Navigator.of(context).pop();
            widget.controller.deleteAccount(password: password);
          },
          child: Text('yes_delete'.tr),
        ),
      ],
    );
  }
}
