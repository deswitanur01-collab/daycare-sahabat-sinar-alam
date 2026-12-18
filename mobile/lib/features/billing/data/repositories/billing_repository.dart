import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../models/invoice_model.dart';
import '../models/payment_model.dart';

class BillingRepository {
  BillingRepository(this._dio);

  final Dio _dio;

  Future<List<InvoiceModel>> getInvoices({
    String? status,
    int? childId,
  }) async {
    try {
      final response = await _dio.get(
        AppConstants.invoices,
        queryParameters: {
          if (status != null && status.isNotEmpty) 'status': status,
          if (childId != null) 'child_id': childId,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => InvoiceModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<InvoiceModel> getInvoiceDetail(int id) async {
    try {
      final response = await _dio.get('${AppConstants.invoices}/$id');
      return InvoiceModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<InvoiceModel> createInvoice({
    required int childId,
    required String type,
    required String billingPeriod,
    required String title,
    double? amount,
    String? dueDate,
    String? notes,
  }) async {
    try {
      final response = await _dio.post(
        AppConstants.invoices,
        data: {
          'child_id': childId,
          'type': type,
          'billing_period': billingPeriod,
          'title': title,
          if (type == 'registration' && amount != null) 'amount': amount,
          if (dueDate != null && dueDate.isNotEmpty) 'due_date': dueDate,
          if (notes != null && notes.isNotEmpty) 'notes': notes,
        },
      );
      return InvoiceModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<InvoiceModel> cancelInvoice(int id) async {
    try {
      final response = await _dio.patch('${AppConstants.invoices}/$id/cancel');
      return InvoiceModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<void> sendReminder(int id) async {
    try {
      await _dio.post('${AppConstants.invoices}/$id/remind');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<int> sendDueReminders() async {
    try {
      final response = await _dio.post('${AppConstants.invoices}/send-reminders');
      final data = response.data['data'] as Map<String, dynamic>?;
      return (data?['sent_count'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<PaymentModel> payInvoice(int id) async {
    try {
      final response = await _dio.post('${AppConstants.invoices}/$id/pay');
      return PaymentModel.fromJson(
        response.data['data'] as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  Future<List<PaymentModel>> getPayments({String? transactionStatus}) async {
    try {
      final response = await _dio.get(
        AppConstants.payments,
        queryParameters: {
          if (transactionStatus != null && transactionStatus.isNotEmpty)
            'transaction_status': transactionStatus,
          'per_page': 50,
        },
      );
      final list = (response.data['data'] as List<dynamic>?) ?? [];
      return list
          .map((item) => PaymentModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }
}

final billingRepositoryProvider = Provider<BillingRepository>((ref) {
  return BillingRepository(ref.watch(dioClientProvider));
});
