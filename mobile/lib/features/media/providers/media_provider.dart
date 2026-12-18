import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/storage/secure_storage_service.dart';
import '../data/models/media_file_model.dart';
import '../data/repositories/media_repository.dart';

final mediaListProvider =
    FutureProvider.family<List<MediaFileModel>, String?>((ref, date) async {
  return ref.watch(mediaRepositoryProvider).getMedia(date: date);
});

final mediaAuthTokenProvider = FutureProvider<String?>((ref) async {
  return ref.watch(secureStorageServiceProvider).getToken();
});
