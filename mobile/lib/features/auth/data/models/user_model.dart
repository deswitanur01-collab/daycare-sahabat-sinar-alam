class ParentProfileModel {
  const ParentProfileModel({
    this.nik,
    this.address,
    this.occupation,
    this.emergencyContactName,
    this.emergencyContactPhone,
  });

  final String? nik;
  final String? address;
  final String? occupation;
  final String? emergencyContactName;
  final String? emergencyContactPhone;

  factory ParentProfileModel.fromJson(Map<String, dynamic> json) {
    return ParentProfileModel(
      nik: json['nik'] as String?,
      address: json['address'] as String?,
      occupation: json['occupation'] as String?,
      emergencyContactName: json['emergency_contact_name'] as String?,
      emergencyContactPhone: json['emergency_contact_phone'] as String?,
    );
  }
}

class UserModel {
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.isActive,
    this.avatarPath,
    this.parentProfile,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final bool isActive;
  final String? avatarPath;
  final ParentProfileModel? parentProfile;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final profileJson = json['parent_profile'];
    return UserModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      role: (json['role'] as String?) ?? 'parent',
      isActive: (json['is_active'] as bool?) ?? true,
      avatarPath: json['avatar_path'] as String?,
      parentProfile: profileJson is Map<String, dynamic>
          ? ParentProfileModel.fromJson(profileJson)
          : null,
    );
  }
}
