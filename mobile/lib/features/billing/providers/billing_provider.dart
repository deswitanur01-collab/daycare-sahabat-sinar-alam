import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/invoice_model.dart';
import '../data/models/payment_model.dart';
import '../data/repositories/billing_repository.dart';

class InvoiceFilterNotifier extends Notifier<String> {
  @override
  String build() => 'all'; // all | unpaid | paid

  void setFilter(String value) => state = value;
}

final invoiceFilterProvider =
    NotifierProvider<InvoiceFilterNotifier, String>(InvoiceFilterNotifier.new);

final invoicesProvider = FutureProvider<List<InvoiceModel>>((ref) async {
  final filter = ref.watch(invoiceFilterProvider);
  final statusParam = filter == 'all' ? null : filter;
  return ref.watch(billingRepositoryProvider).getInvoices(status: statusParam);
});

final invoiceDetailProvider =
    FutureProvider.family<InvoiceModel, int>((ref, id) async {
  return ref.watch(billingRepositoryProvider).getInvoiceDetail(id);
});

final paymentsProvider = FutureProvider<List<PaymentModel>>((ref) async {
  return ref.watch(billingRepositoryProvider).getPayments();
});
