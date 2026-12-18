import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/development_report_model.dart';
import '../data/repositories/report_repository.dart';

class ReportStatusFilterNotifier extends Notifier<String> {
  @override
  String build() => 'all'; // all | draft | published

  void setFilter(String value) => state = value;
}

final reportStatusFilterProvider =
    NotifierProvider<ReportStatusFilterNotifier, String>(
  ReportStatusFilterNotifier.new,
);

final reportsProvider =
    FutureProvider<List<DevelopmentReportModel>>((ref) async {
  final filter = ref.watch(reportStatusFilterProvider);
  final statusParam = filter == 'all' ? null : filter;
  return ref.watch(reportRepositoryProvider).getReports(status: statusParam);
});

final reportDetailProvider =
    FutureProvider.family<DevelopmentReportModel, int>((ref, id) async {
  return ref.watch(reportRepositoryProvider).getReportDetail(id);
});
