/// Immutable user profile data model.
class UserProfileModel {
  const UserProfileModel({
    required this.name,
    required this.phone,
    this.photoPath,
  });

  final String name;
  final String phone;
  final String? photoPath;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'RB';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfileModel copyWith({
    String? name,
    String? phone,
    String? photoPath,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      photoPath: photoPath ?? this.photoPath,
    );
  }
}
