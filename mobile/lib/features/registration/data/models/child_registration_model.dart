import '../../../auth/data/models/user_model.dart';
import '../../../packages/data/models/package_model.dart';

class ChildRegistrationModel {
  const ChildRegistrationModel({
    required this.id,
    required this.parentId,
    required this.packageId,
    required this.childName,
    required this.gender,
    required this.birthDate,
    required this.status,
    required this.kkDocumentUrl,
    required this.birthCertificateUrl,
    this.nickname,
    this.birthPlace,
    this.allergies,
    this.specialNotes,
    this.rejectionReason,
    this.verifiedAt,
    this.package,
    this.parent,
    this.childId,
  });

  final int id;
  final int parentId;
  final int packageId;
  final String childName;
  final String gender;
  final String birthDate;
  final String status;
  final String kkDocumentUrl;
  final String birthCertificateUrl;
  final String? nickname;
  final String? birthPlace;
  final String? allergies;
  final String? specialNotes;
  final String? rejectionReason;
  final String? verifiedAt;
  final PackageModel? package;
  final UserModel? parent;
  final int? childId;

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  factory ChildRegistrationModel.fromJson(Map<String, dynamic> json) {
    return ChildRegistrationModel(
      id: (json['id'] as num).toInt(),
      parentId: (json['parent_id'] as num).toInt(),
      packageId: (json['package_id'] as num).toInt(),
      childName: (json['child_name'] as String?) ?? '',
      gender: (json['gender'] as String?) ?? 'L',
      birthDate: (json['birth_date'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      kkDocumentUrl: (json['kk_document_url'] as String?) ?? '',
      birthCertificateUrl: (json['birth_certificate_url'] as String?) ?? '',
      nickname: json['nickname'] as String?,
      birthPlace: json['birth_place'] as String?,
      allergies: json['allergies'] as String?,
      specialNotes: json['special_notes'] as String?,
      rejectionReason: json['rejection_reason'] as String?,
      verifiedAt: json['verified_at'] as String?,
      package: json['package'] is Map<String, dynamic>
          ? PackageModel.fromJson(json['package'] as Map<String, dynamic>)
          : null,
      parent: json['parent'] is Map<String, dynamic>
          ? UserModel.fromJson(json['parent'] as Map<String, dynamic>)
          : null,
      childId: (json['child_id'] as num?)?.toInt(),
    );
  }
}
