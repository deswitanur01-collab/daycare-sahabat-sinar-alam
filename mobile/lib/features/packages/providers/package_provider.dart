import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/package_model.dart';
import '../data/repositories/package_repository.dart';

final activePackagesProvider = FutureProvider<List<PackageModel>>((ref) async {
  return ref.watch(packageRepositoryProvider).getPackages(isActive: true);
});

final allPackagesProvider = FutureProvider<List<PackageModel>>((ref) async {
  return ref.watch(packageRepositoryProvider).getPackages();
});
