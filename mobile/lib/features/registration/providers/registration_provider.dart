import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/child_registration_model.dart';
import '../data/repositories/registration_repository.dart';

final registrationListProvider = FutureProvider.family<List<ChildRegistrationModel>, String?>(
  (ref, statusFilter) async {
    return ref.watch(registrationRepositoryProvider).getRegistrations(status: statusFilter);
  },
);

final registrationDetailProvider = FutureProvider.family<ChildRegistrationModel, int>(
  (ref, id) async {
    return ref.watch(registrationRepositoryProvider).getRegistrationDetail(id);
  },
);
