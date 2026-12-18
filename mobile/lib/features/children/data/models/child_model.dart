import '../../../auth/data/models/user_model.dart';
import '../../../packages/data/models/package_model.dart';

class ChildModel {
  const ChildModel({
    required this.id,
    required this.parentId,
    required this.packageId,
    required this.fullName,
    required this.gender,
    required this.birthDate,
    required this.status,
    this.registrationId,
    this.nickname,
    this.birthPlace,
    this.allergies,
    this.specialNotes,
    this.package,
    this.parent,
  });

  final int id;
  final int parentId;
  final int packageId;
  final String fullName;
  final String gender;
  final String birthDate;
  final String status;
  final int? registrationId;
  final String? nickname;
  final String? birthPlace;
  final String? allergies;
  final String? specialNotes;
  final PackageModel? package;
  final UserModel? parent;

  factory ChildModel.fromJson(Map<String, dynamic> json) {
    return ChildModel(
      id: (json['id'] as num).toInt(),
      parentId: (json['parent_id'] as num).toInt(),
      packageId: (json['package_id'] as num).toInt(),
      fullName: (json['full_name'] as String?) ?? '',
      gender: (json['gender'] as String?) ?? 'L',
      birthDate: (json['birth_date'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'active',
      registrationId: (json['registration_id'] as num?)?.toInt(),
      nickname: json['nickname'] as String?,
      birthPlace: json['birth_place'] as String?,
      allergies: json['allergies'] as String?,
      specialNotes: json['special_notes'] as String?,
      package: json['package'] is Map<String, dynamic>
          ? PackageModel.fromJson(json['package'] as Map<String, dynamic>)
          : null,
      parent: json['parent'] is Map<String, dynamic>
          ? UserModel.fromJson(json['parent'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ParentSummaryModel {
  const ParentSummaryModel({
    required this.user,
    required this.childrenCount,
  });

  final UserModel user;
  final int childrenCount;

  factory ParentSummaryModel.fromJson(Map<String, dynamic> json) {
    return ParentSummaryModel(
      user: UserModel.fromJson(json),
      childrenCount: (json['children_count'] as num?)?.toInt() ?? 0,
    );
  }
}
