/// Model holding configuration and target phone number for OTP verification.
class VerifyNumberModel {
  const VerifyNumberModel({
    required this.phoneNumber,
    this.otpLength = 6,
    this.resendDurationSeconds = 60,
  });

  final String phoneNumber;
  final int otpLength;
  final int resendDurationSeconds;
}
