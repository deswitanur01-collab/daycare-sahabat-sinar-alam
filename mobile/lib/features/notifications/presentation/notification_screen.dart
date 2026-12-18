import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../data/models/notification_model.dart';
import '../data/repositories/notification_repository.dart';
import '../providers/notification_provider.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  bool _busy = false;

  Future<void> _markAllRead() async {
    setState(() => _busy = true);
    try {
      await ref.read(notificationRepositoryProvider).markAllAsRead();
      ref.invalidate(notificationsProvider);
      ref.invalidate(parentDashboardProvider);
      ref.invalidate(caregiverDashboardProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Semua notifikasi ditandai telah dibaca.'),
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _markOneRead(NotificationModel item) async {
    if (item.isRead) return;
    try {
      await ref.read(notificationRepositoryProvider).markAsRead(item.id);
      ref.invalidate(notificationsProvider);
      ref.invalidate(parentDashboardProvider);
      ref.invalidate(caregiverDashboardProvider);
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }

  Future<void> _openBroadcastDialog() async {
    final titleCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final sent = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kirim Pengumuman'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Pengumuman',
                  hintText: 'Contoh: Informasi Libur Daycare',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Judul wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: msgCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Isi Pesan',
                  hintText: 'Tulis informasi untuk seluruh orang tua...',
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Pesan wajib diisi' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              try {
                final count = await ref
                    .read(notificationRepositoryProvider)
                    .broadcastAnnouncement(
                      title: titleCtrl.text.trim(),
                      message: msgCtrl.text.trim(),
                    );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(count);
                }
              } on ApiException catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(content: Text(e.message)),
                  );
                }
              }
            },
            child: const Text('Kirim'),
          ),
        ],
      ),
    );

    if (sent != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengumuman dikirim ke $sent orang tua.')),
      );
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'invoice_created':
      case 'invoice_due_reminder':
        return Icons.receipt_long_rounded;
      case 'payment_success':
      case 'payment_received':
        return Icons.verified_rounded;
      case 'report_published':
        return Icons.menu_book_rounded;
      case 'late_pickup':
        return Icons.access_time_filled_rounded;
      case 'announcement':
        return Icons.campaign_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final notifAsync = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: isCaregiver
          ? FloatingActionButton.extended(
              onPressed: _openBroadcastDialog,
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.campaign_rounded),
              label: const Text('Pengumuman'),
            )
          : null,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Notifikasi',
            subtitle: 'Pemberitahuan & pengingat pembayaran dalam aplikasi',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            trailing: TextButton(
              onPressed: _busy ? null : _markAllRead,
              child: const Text(
                'Baca Semua',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(notificationsProvider),
              child: notifAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    BentoCard(
                      child: Text(
                        err.toString(),
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    ),
                  ],
                ),
                data: (res) {
                  if (res.items.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: const [
                        BentoCard(
                          child: Text(
                            'Belum ada notifikasi.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
                    itemCount: res.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = res.items[index];
                      return BentoCard(
                        onTap: () => _markOneRead(item),
                        backgroundColor:
                            item.isRead ? Colors.white : AppColors.mint,
                        borderColor: item.isRead
                            ? AppColors.border
                            : AppColors.lightMint,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: item.isRead
                                    ? AppColors.background
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _iconForType(item.type),
                                color: item.isRead
                                    ? AppColors.secondaryText
                                    : AppColors.emerald,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          item.title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: item.isRead
                                                    ? FontWeight.w500
                                                    : FontWeight.w700,
                                              ),
                                        ),
                                      ),
                                      if (!item.isRead)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: AppColors.warmOrange,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.message,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
