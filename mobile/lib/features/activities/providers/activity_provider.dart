import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/daily_activity_model.dart';
import '../data/repositories/activity_repository.dart';

final activityListProvider =
    FutureProvider.family<List<DailyActivityModel>, String?>((ref, date) async {
  return ref.watch(activityRepositoryProvider).getActivities(date: date);
});
