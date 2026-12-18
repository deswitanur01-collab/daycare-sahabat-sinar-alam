import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/child_registration_model.dart';
import '../data/repositories/registration_repository.dart';
import '../providers/registration_provider.dart';

class RegistrationDetailScreen extends ConsumerStatefulWidget {
  const RegistrationDetailScreen({super.key, required this.registrationId});

  final int registrationId;

  @override
  ConsumerState<RegistrationDetailScreen> createState() =>
      _RegistrationDetailScreenState();
}

class _RegistrationDetailScreenState
    extends ConsumerState<RegistrationDetailScreen> {
  bool _processing = false;

  Future<void> _verify(
    ChildRegistrationModel reg, {
    required String status,
    String? reason,
  }) async {
    setState(() => _processing = true);
    try {
      await ref.read(registrationRepositoryProvider).verifyRegistration(
            id: reg.id,
            status: status,
            rejectionReason: reason,
          );
      ref.invalidate(registrationDetailProvider(reg.id));
      ref.invalidate(registrationListProvider(null));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(status == 'approved'
              ? 'Pendaftaran disetujui.'
              : 'Pendaftaran ditolak dengan catatan.'),
          backgroundColor:
              status == 'approved' ? AppColors.emerald : AppColors.warmOrange,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
      );
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  Future<void> _showRejectDialog(ChildRegistrationModel reg) async {
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tolak Pendaftaran'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Catatan Perbaikan *',
            hintText: 'Contoh: Foto KK kurang jelas.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isEmpty) return;
              Navigator.pop(ctx, controller.text.trim());
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Tolak'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (reason != null && reason.isNotEmpty) {
      await _verify(reg, status: 'rejected', reason: reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authSessionProvider);
    final detailAsync =
        ref.watch(registrationDetailProvider(widget.registrationId));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (reg) {
          final (badgeLabel, tone) = switch (reg.status) {
            'approved' => ('Disetujui', StatusBadgeTone.success),
            'rejected' => ('Ditolak', StatusBadgeTone.danger),
            _ => ('Menunggu Verifikasi', StatusBadgeTone.warning),
          };

          return SingleChildScrollView(
            child: Column(
              children: [
                CurvedGreenHeader(
                  title: reg.childName,
                  subtitle: reg.package?.name ?? 'Detail Pendaftaran',
                  trailing: IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: AppColors.white),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      BentoCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Status Pendaftaran',
                                    style:
                                        Theme.of(context).textTheme.titleMedium),
                                StatusBadge(label: badgeLabel, tone: tone),
                              ],
                            ),
                            const Divider(height: 24),
                            _InfoRow('Nama Lengkap', reg.childName),
                            _InfoRow('Panggilan', reg.nickname ?? '-'),
                            _InfoRow('Jenis Kelamin',
                                reg.gender == 'L' ? 'Laki-laki' : 'Perempuan'),
                            _InfoRow('Tempat, Tgl Lahir',
                                '${reg.birthPlace ?? '-'}, ${reg.birthDate}'),
                            _InfoRow('Alergi', reg.allergies ?? '-'),
                            _InfoRow('Catatan Khusus', reg.specialNotes ?? '-'),
                            if (reg.parent != null)
                              _InfoRow('Orang Tua',
                                  '${reg.parent!.name} (${reg.parent!.phone})'),
                            if (reg.isRejected &&
                                reg.rejectionReason != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Catatan Perbaikan: ${reg.rejectionReason}',
                                  style: const TextStyle(color: AppColors.danger),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (authState.isParent && reg.isRejected)
                        ElevatedButton.icon(
                          onPressed: () => context.push(
                            '/registrations/${reg.id}/edit',
                            extra: reg,
                          ),
                          icon: const Icon(Icons.edit_rounded),
                          label: const Text('Perbaiki & Kirim Ulang'),
                        ),
                      if (authState.isHeadCaregiver && reg.isPending) ...[
                        ElevatedButton.icon(
                          onPressed: _processing
                              ? null
                              : () => _verify(reg, status: 'approved'),
                          icon: const Icon(Icons.check_circle_outline_rounded),
                          label: const Text('Setujui Pendaftaran'),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed:
                              _processing ? null : () => _showRejectDialog(reg),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.danger),
                          ),
                          icon: const Icon(Icons.cancel_outlined),
                          label: const Text('Tolak dengan Catatan'),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
