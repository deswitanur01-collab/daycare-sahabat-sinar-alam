import 'package:intl/intl.dart';
import 'payment_model.dart';

class InvoiceModel {
  const InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.type,
    required this.childId,
    required this.parentId,
    required this.billingPeriod,
    required this.title,
    required this.amount,
    required this.status,
    this.packageId,
    this.dueDate,
    this.notes,
    this.childName,
    this.parentName,
    this.packageName,
    this.payments = const [],
    this.createdAt,
  });

  final int id;
  final String invoiceNumber;
  final String type; // registration | activity
  final int childId;
  final int parentId;
  final int? packageId;
  final String billingPeriod;
  final String title;
  final double amount;
  final String? dueDate;
  final String status; // unpaid | pending | paid | expired | cancelled
  final String? notes;
  final String? childName;
  final String? parentName;
  final String? packageName;
  final List<PaymentModel> payments;
  final String? createdAt;

  String get typeLabel =>
      type == 'registration' ? 'Biaya Pendaftaran' : 'Biaya Kegiatan';

  bool get isPaid => status == 'paid';
  bool get isCancelled => status == 'cancelled';
  bool get canPay => !isPaid && !isCancelled;

  bool get isOverdue {
    if (isPaid || isCancelled || dueDate == null) return false;
    final parsed = DateTime.tryParse(dueDate!);
    if (parsed == null) return false;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final dueOnly = DateTime(parsed.year, parsed.month, parsed.day);
    return dueOnly.isBefore(todayOnly);
  }

  String get statusLabel {
    if (isOverdue) return 'Lewat Tempo';
    switch (status) {
      case 'paid':
        return 'Lunas';
      case 'pending':
        return 'Menunggu Bayar';
      case 'expired':
        return 'Kedaluwarsa';
      case 'cancelled':
        return 'Dibatalkan';
      case 'unpaid':
      default:
        return 'Belum Lunas';
    }
  }

  String get formattedAmount {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    final child = json['child'] as Map<String, dynamic>?;
    final parent = json['parent'] as Map<String, dynamic>?;
    final pkg = json['package'] as Map<String, dynamic>?;
    final rawPayments = (json['payments'] as List<dynamic>?) ?? [];

    return InvoiceModel(
      id: (json['id'] as num).toInt(),
      invoiceNumber: (json['invoice_number'] as String?) ?? '',
      type: (json['type'] as String?) ?? 'activity',
      childId: (json['child_id'] as num).toInt(),
      parentId: (json['parent_id'] as num).toInt(),
      packageId: (json['package_id'] as num?)?.toInt(),
      billingPeriod: (json['billing_period'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      dueDate: json['due_date'] as String?,
      status: (json['status'] as String?) ?? 'unpaid',
      notes: json['notes'] as String?,
      childName: child?['full_name'] as String?,
      parentName: parent?['name'] as String?,
      packageName: pkg != null
          ? '${pkg['name'] ?? ''}${pkg['age_group'] != null ? ' (${pkg['age_group']})' : ''}'
          : null,
      payments: rawPayments
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      createdAt: json['created_at'] as String?,
    );
  }
}
