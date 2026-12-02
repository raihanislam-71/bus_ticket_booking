import 'package:get/get.dart';

import '../controllers/change_password_controller.dart';

/// Binding for the Change Password module.
class ChangePasswordBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChangePasswordController>(ChangePasswordController.new);
  }
}
