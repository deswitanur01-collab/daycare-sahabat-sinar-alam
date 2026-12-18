import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/attendance_model.dart';
import '../data/repositories/attendance_repository.dart';

final attendanceListProvider =
    FutureProvider.family<List<AttendanceModel>, String?>((ref, date) async {
  return ref.watch(attendanceRepositoryProvider).getAttendances(date: date);
});
