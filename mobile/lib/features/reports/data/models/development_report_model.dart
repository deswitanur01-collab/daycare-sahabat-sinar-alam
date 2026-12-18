class DevelopmentReportModel {
  const DevelopmentReportModel({
    required this.id,
    required this.childId,
    required this.semester,
    required this.academicYear,
    required this.status,
    this.ageInMonths,
    this.fineMotorNotes,
    this.grossMotorNotes,
    this.languageSpeechNotes,
    this.socialIndependenceNotes,
    this.conclusion,
    this.recommendation,
    this.publishedAt,
    this.childName,
    this.creatorName,
    this.createdAt,
  });

  final int id;
  final int childId;
  final String semester; // ganjil | genap
  final String academicYear;
  final int? ageInMonths;
  final String? fineMotorNotes;
  final String? grossMotorNotes;
  final String? languageSpeechNotes;
  final String? socialIndependenceNotes;
  final String? conclusion;
  final String? recommendation;
  final String status; // draft | published
  final String? publishedAt;
  final String? childName;
  final String? creatorName;
  final String? createdAt;

  bool get isPublished => status == 'published';
  bool get isDraft => status == 'draft';

  String get semesterLabel =>
      semester == 'genap' ? 'Semester Genap' : 'Semester Ganjil';

  String get statusLabel => isPublished ? 'Terbit' : 'Draft';

  String get ageLabel {
    if (ageInMonths == null) return '-';
    final years = ageInMonths! ~/ 12;
    final months = ageInMonths! % 12;
    if (years == 0) return '$months bulan';
    if (months == 0) return '$years tahun';
    return '$years tahun $months bulan';
  }

  factory DevelopmentReportModel.fromJson(Map<String, dynamic> json) {
    final child = json['child'] as Map<String, dynamic>?;
    final creator = json['creator'] as Map<String, dynamic>?;
    return DevelopmentReportModel(
      id: (json['id'] as num).toInt(),
      childId: (json['child_id'] as num).toInt(),
      semester: (json['semester'] as String?) ?? 'ganjil',
      academicYear: (json['academic_year'] as String?) ?? '',
      ageInMonths: (json['age_in_months'] as num?)?.toInt(),
      fineMotorNotes: json['fine_motor_notes'] as String?,
      grossMotorNotes: json['gross_motor_notes'] as String?,
      languageSpeechNotes: json['language_speech_notes'] as String?,
      socialIndependenceNotes: json['social_independence_notes'] as String?,
      conclusion: json['conclusion'] as String?,
      recommendation: json['recommendation'] as String?,
      status: (json['status'] as String?) ?? 'draft',
      publishedAt: json['published_at'] as String?,
      childName: child?['full_name'] as String?,
      creatorName: creator?['name'] as String?,
      createdAt: json['created_at'] as String?,
    );
  }
}
