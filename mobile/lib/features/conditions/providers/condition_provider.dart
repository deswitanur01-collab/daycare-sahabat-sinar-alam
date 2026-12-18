import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/child_condition_model.dart';
import '../data/repositories/condition_repository.dart';

final conditionListProvider =
    FutureProvider.family<List<ChildConditionModel>, String?>(
        (ref, date) async {
  return ref.watch(conditionRepositoryProvider).getConditions(date: date);
});
