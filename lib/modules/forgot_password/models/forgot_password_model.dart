/// Model holding the phone number for password reset OTP request.
class ForgotPasswordModel {
  const ForgotPasswordModel({required this.phoneNumber});

  final String phoneNumber;

  Map<String, dynamic> toJson() {
    return {'phoneNumber': phoneNumber};
  }
}
