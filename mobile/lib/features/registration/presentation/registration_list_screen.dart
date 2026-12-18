import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routing/app_router.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/child_registration_model.dart';
import '../providers/registration_provider.dart';

class RegistrationListScreen extends ConsumerStatefulWidget {
  const RegistrationListScreen({super.key});

  @override
  ConsumerState<RegistrationListScreen> createState() =>
      _RegistrationListScreenState();
}

class _RegistrationListScreenState
    extends ConsumerState<RegistrationListScreen> {
  String? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final isParent = ref.watch(authSessionProvider).isParent;
    final asyncList = ref.watch(registrationListProvider(_statusFilter));

    return Scaffold(
      floatingActionButton: isParent
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.registrationNew),
              backgroundColor: AppColors.emerald,
              foregroundColor: AppColors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Daftar Anak'),
            )
          : null,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: isParent ? 'Pendaftaran Anak' : 'Verifikasi Pendaftaran',
            subtitle: isParent
                ? 'Pantau status pendaftaran & dokumen anak Anda'
                : 'Periksa dan verifikasi pendaftaran anak baru',
            trailing: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: _statusFilter == null,
                    onTap: () => setState(() => _statusFilter = null),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Menunggu',
                    selected: _statusFilter == 'pending',
                    onTap: () => setState(() => _statusFilter = 'pending'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Disetujui',
                    selected: _statusFilter == 'approved',
                    onTap: () => setState(() => _statusFilter = 'approved'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Ditolak',
                    selected: _statusFilter == 'rejected',
                    onTap: () => setState(() => _statusFilter = 'rejected'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: asyncList.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: BentoCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(err.toString()),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(
                              registrationListProvider(_statusFilter)),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: BentoCard(
                        child: Text(
                          isParent
                              ? 'Belum ada pendaftaran anak. Tekan "Daftar Anak" untuk memulai.'
                              : 'Tidak ada data pendaftaran pada filter ini.',
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(registrationListProvider(_statusFilter)),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final reg = items[index];
                      return _RegistrationCard(
                        registration: reg,
                        onTap: () =>
                            context.push('/registrations/${reg.id}'),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.mint,
      labelStyle: TextStyle(
        color: selected ? AppColors.forestGreen : AppColors.secondaryText,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }
}

class _RegistrationCard extends StatelessWidget {
  const _RegistrationCard({
    required this.registration,
    required this.onTap,
  });

  final ChildRegistrationModel registration;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (badgeLabel, tone) = switch (registration.status) {
      'approved' => ('Disetujui', StatusBadgeTone.success),
      'rejected' => ('Ditolak', StatusBadgeTone.danger),
      _ => ('Menunggu', StatusBadgeTone.warning),
    };

    return BentoCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  registration.childName,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              StatusBadge(label: badgeLabel, tone: tone),
            ],
          ),
          const SizedBox(height: 6),
          if (registration.package != null)
            Text(
              'Paket: ${registration.package!.name} (${registration.package!.ageGroup})',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (registration.parent != null)
            Text(
              'Orang Tua: ${registration.parent!.name}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          if (registration.isRejected &&
              registration.rejectionReason != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.dangerSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Catatan: ${registration.rejectionReason}',
                style: const TextStyle(color: AppColors.danger, fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
