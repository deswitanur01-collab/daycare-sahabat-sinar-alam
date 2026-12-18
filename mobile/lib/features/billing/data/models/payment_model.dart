import 'package:intl/intl.dart';

class PaymentModel {
  const PaymentModel({
    required this.id,
    required this.invoiceId,
    required this.orderId,
    required this.grossAmount,
    required this.transactionStatus,
    this.snapToken,
    this.paymentUrl,
    this.paymentType,
    this.transactionId,
    this.paidAt,
    this.createdAt,
    this.invoiceTitle,
    this.childName,
  });

  final int id;
  final int invoiceId;
  final String orderId;
  final double grossAmount;
  final String transactionStatus;
  final String? snapToken;
  final String? paymentUrl;
  final String? paymentType;
  final String? transactionId;
  final String? paidAt;
  final String? createdAt;
  final String? invoiceTitle;
  final String? childName;

  String get formattedAmount {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(grossAmount);
  }

  String get statusLabel {
    switch (transactionStatus) {
      case 'settlement':
      case 'capture':
        return 'Berhasil';
      case 'pending':
        return 'Menunggu';
      case 'expire':
        return 'Kedaluwarsa';
      case 'cancel':
      case 'deny':
        return 'Gagal / Batal';
      default:
        return transactionStatus;
    }
  }

  String get paymentMethodLabel {
    if (paymentType == null || paymentType!.isEmpty) {
      return 'Midtrans Snap';
    }
    switch (paymentType) {
      case 'qris':
      case 'gopay':
        return 'QRIS / GoPay';
      case 'bank_transfer':
        return 'Virtual Account Bank';
      case 'echannel':
        return 'Mandiri Bill';
      case 'shopeepay':
        return 'ShopeePay';
      default:
        return paymentType!.replaceAll('_', ' ').toUpperCase();
    }
  }

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    final invoice = json['invoice'] as Map<String, dynamic>?;
    final child = invoice?['child'] as Map<String, dynamic>?;
    return PaymentModel(
      id: (json['id'] as num).toInt(),
      invoiceId: (json['invoice_id'] as num).toInt(),
      orderId: (json['order_id'] as String?) ?? '',
      grossAmount: (json['gross_amount'] as num?)?.toDouble() ?? 0,
      transactionStatus: (json['transaction_status'] as String?) ?? 'pending',
      snapToken: json['snap_token'] as String?,
      paymentUrl: json['payment_url'] as String?,
      paymentType: json['payment_type'] as String?,
      transactionId: json['transaction_id'] as String?,
      paidAt: json['paid_at'] as String?,
      createdAt: json['created_at'] as String?,
      invoiceTitle: invoice?['title'] as String?,
      childName: child?['full_name'] as String?,
    );
  }
}
