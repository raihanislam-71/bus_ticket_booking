/// Model representing an active counter support entry from Firestore `counter_support`.
class CounterSupportModel {
  const CounterSupportModel({
    required this.counterId,
    required this.counterName,
    required this.supportName,
    required this.phoneNumber,
    required this.email,
    required this.isActive,
  });

  final String counterId;
  final String counterName;
  final String supportName;
  final String phoneNumber;
  final String email;
  final bool isActive;

  factory CounterSupportModel.fromFirestore(
    String id,
    Map<String, dynamic> data,
  ) {
    return CounterSupportModel(
      counterId: (data['counterId'] as String?)?.trim().isNotEmpty == true
          ? (data['counterId'] as String).trim()
          : id,
      counterName: (data['counterName'] ?? '').toString().trim(),
      supportName: (data['supportName'] ?? '').toString().trim(),
      phoneNumber: (data['phoneNumber'] ?? '').toString().trim(),
      email: (data['email'] ?? '').toString().trim(),
      isActive: data['isActive'] == true,
    );
  }
}
