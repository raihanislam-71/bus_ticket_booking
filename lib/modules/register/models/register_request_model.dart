/// Model representing user registration details.
class RegisterRequestModel {
  const RegisterRequestModel({
    required this.fullName,
    required this.phoneNumber,
    required this.email,
    required this.password,
  });

  final String fullName;
  final String phoneNumber;
  final String email;
  final String password;

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'email': email,
      'password': password,
    };
  }
}
