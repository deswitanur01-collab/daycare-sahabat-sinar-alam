import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/history_repository.dart';

final childHistoryProvider = FutureProvider.family<ChildHistoryModel,
    ({int childId, String period})>((ref, args) async {
  return ref.watch(historyRepositoryProvider).getChildHistory(
        childId: args.childId,
        period: args.period,
      );
});
