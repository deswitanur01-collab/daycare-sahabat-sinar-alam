import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/child_model.dart';
import '../data/repositories/child_repository.dart';

final childrenListProvider =
    FutureProvider.family<List<ChildModel>, String?>((ref, query) async {
  return ref.watch(childRepositoryProvider).getChildren(query: query);
});

final childDetailProvider =
    FutureProvider.family<ChildModel, int>((ref, id) async {
  return ref.watch(childRepositoryProvider).getChildDetail(id);
});

final parentsListProvider =
    FutureProvider.family<List<ParentSummaryModel>, String?>((ref, query) async {
  return ref.watch(childRepositoryProvider).getParents(query: query);
});
