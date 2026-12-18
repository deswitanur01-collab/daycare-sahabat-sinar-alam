import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';

final notificationsProvider =
    FutureProvider<NotificationListResponse>((ref) async {
  return ref.watch(notificationRepositoryProvider).getNotifications();
});
