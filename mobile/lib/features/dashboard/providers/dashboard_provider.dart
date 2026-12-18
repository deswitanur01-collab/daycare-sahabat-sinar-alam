import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/dashboard_model.dart';
import '../data/repositories/dashboard_repository.dart';

final parentDashboardProvider =
    FutureProvider<ParentDashboardModel>((ref) async {
  return ref.watch(dashboardRepositoryProvider).getParentDashboard();
});

final caregiverDashboardProvider =
    FutureProvider<CaregiverDashboardModel>((ref) async {
  return ref.watch(dashboardRepositoryProvider).getCaregiverDashboard();
});
