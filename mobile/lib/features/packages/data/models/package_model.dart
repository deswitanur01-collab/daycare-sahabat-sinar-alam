import 'package:intl/intl.dart';

class PackageModel {
  const PackageModel({
    required this.id,
    required this.name,
    required this.ageGroup,
    required this.durationType,
    required this.price,
    required this.isActive,
    this.minAgeMonths,
    this.maxAgeMonths,
    this.description,
  });

  final int id;
  final String name;
  final String ageGroup;
  final String durationType;
  final double price;
  final bool isActive;
  final int? minAgeMonths;
  final int? maxAgeMonths;
  final String? description;

  String get durationLabel {
    switch (durationType) {
      case 'daily':
        return 'Harian';
      case 'weekly':
        return 'Mingguan';
      case 'monthly':
      default:
        return 'Bulanan';
    }
  }

  String get durationUnit {
    switch (durationType) {
      case 'daily':
        return '/ hari';
      case 'weekly':
        return '/ minggu';
      case 'monthly':
      default:
        return '/ bulan';
    }
  }

  String get formattedPrice {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(price);
  }

  factory PackageModel.fromJson(Map<String, dynamic> json) {
    return PackageModel(
      id: (json['id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      ageGroup: (json['age_group'] as String?) ?? '',
      durationType: (json['duration_type'] as String?) ?? 'monthly',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      isActive: (json['is_active'] as bool?) ?? true,
      minAgeMonths: (json['min_age_months'] as num?)?.toInt(),
      maxAgeMonths: (json['max_age_months'] as num?)?.toInt(),
      description: json['description'] as String?,
    );
  }
}
