/// Model holding configuration and target phone number for OTP verification.
class VerifyNumberModel {
  const VerifyNumberModel({
    required this.phoneNumber,
    this.otpLength = 4,
    this.resendDurationSeconds = 30,
  });

  final String phoneNumber;
  final int otpLength;
  final int resendDurationSeconds;
}
