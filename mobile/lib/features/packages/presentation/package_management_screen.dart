import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/package_model.dart';
import '../data/repositories/package_repository.dart';
import '../providers/package_provider.dart';

class PackageManagementScreen extends ConsumerWidget {
  const PackageManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final packagesAsync = isCaregiver
        ? ref.watch(allPackagesProvider)
        : ref.watch(activePackagesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: isCaregiver
          ? FloatingActionButton.extended(
              onPressed: () => _openPackageFormDialog(context, ref),
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah Paket'),
            )
          : null,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Paket & Tarif Layanan',
            subtitle: isCaregiver
                ? 'Kelola paket harian, mingguan, & bulanan sesuai usia'
                : 'Daftar tarif layanan Daycare Sahabat Sinar Alam',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(allPackagesProvider);
                ref.invalidate(activePackagesProvider);
              },
              child: packagesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    BentoCard(
                      child: Column(
                        children: [
                          Text(
                            err.toString(),
                            style: const TextStyle(color: Colors.redAccent),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: () {
                              ref.invalidate(allPackagesProvider);
                              ref.invalidate(activePackagesProvider);
                            },
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                data: (packages) {
                  if (packages.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: const [
                        BentoCard(
                          child: Text(
                            'Belum ada paket layanan terdaftar.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                    itemCount: packages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final pkg = packages[index];
                      return _PackageCard(
                        package: pkg,
                        isCaregiver: isCaregiver,
                        onEdit: () =>
                            _openPackageFormDialog(context, ref, existing: pkg),
                        onDelete: () => _confirmDelete(context, ref, pkg),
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

  Future<void> _openPackageFormDialog(
    BuildContext context,
    WidgetRef ref, {
    PackageModel? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final ageGroupCtrl = TextEditingController(text: existing?.ageGroup ?? '');
    final minAgeCtrl = TextEditingController(
      text: existing?.minAgeMonths?.toString() ?? '',
    );
    final maxAgeCtrl = TextEditingController(
      text: existing?.maxAgeMonths?.toString() ?? '',
    );
    final priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toInt().toString() : '',
    );
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    String durationType = existing?.durationType ?? 'monthly';
    bool isActive = existing?.isActive ?? true;
    final formKey = GlobalKey<FormState>();

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? 'Tambah Paket' : 'Ubah Paket'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nama Paket',
                          hintText: 'Contoh: Paket Bulanan',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama paket wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: durationType,
                        decoration:
                            const InputDecoration(labelText: 'Jenis Durasi'),
                        items: const [
                          DropdownMenuItem(
                              value: 'daily', child: Text('Harian')),
                          DropdownMenuItem(
                              value: 'weekly', child: Text('Mingguan')),
                          DropdownMenuItem(
                              value: 'monthly', child: Text('Bulanan')),
                        ],
                        onChanged: (v) {
                          if (v != null) {
                            setDialogState(() => durationType = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: ageGroupCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Kelompok Usia',
                          hintText: 'Contoh: Di bawah 1 tahun',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Kelompok usia wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: minAgeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Min Usia (bln)',
                                hintText: '0',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextFormField(
                              controller: maxAgeCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Maks Usia (bln)',
                                hintText: '11',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Tarif (Rp)',
                          hintText: '700000',
                        ),
                        validator: (v) {
                          final parsed = double.tryParse(v?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Tarif harus lebih dari 0';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: descCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Keterangan (Opsional)',
                        ),
                      ),
                      if (existing != null) ...[
                        const SizedBox(height: 8),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Paket Aktif'),
                          value: isActive,
                          onChanged: (v) => setDialogState(() => isActive = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final repo = ref.read(packageRepositoryProvider);
                    try {
                      final minAge = int.tryParse(minAgeCtrl.text.trim());
                      final maxAge = int.tryParse(maxAgeCtrl.text.trim());
                      final price = double.parse(priceCtrl.text.trim());

                      if (existing == null) {
                        await repo.createPackage(
                          name: nameCtrl.text.trim(),
                          ageGroup: ageGroupCtrl.text.trim(),
                          durationType: durationType,
                          price: price,
                          minAgeMonths: minAge,
                          maxAgeMonths: maxAge,
                          description: descCtrl.text.trim(),
                        );
                      } else {
                        await repo.updatePackage(
                          existing.id,
                          name: nameCtrl.text.trim(),
                          ageGroup: ageGroupCtrl.text.trim(),
                          durationType: durationType,
                          price: price,
                          minAgeMonths: minAge,
                          maxAgeMonths: maxAge,
                          description: descCtrl.text.trim(),
                          isActive: isActive,
                        );
                      }

                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop(true);
                      }
                    } on ApiException catch (e) {
                      if (dialogContext.mounted) {
                        ScaffoldMessenger.of(dialogContext).showSnackBar(
                          SnackBar(content: Text(e.message)),
                        );
                      }
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true) {
      ref.invalidate(allPackagesProvider);
      ref.invalidate(activePackagesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(existing == null
                ? 'Paket baru berhasil ditambahkan.'
                : 'Paket berhasil diperbarui.'),
          ),
        );
      }
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    PackageModel pkg,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus / Nonaktifkan Paket'),
        content: Text(
          'Hapus "${pkg.name} (${pkg.ageGroup})"? Jika paket sudah digunakan pada data anak atau tagihan, paket akan dinonaktifkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await ref.read(packageRepositoryProvider).deletePackage(pkg.id);
      ref.invalidate(allPackagesProvider);
      ref.invalidate(activePackagesProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Paket berhasil diperbarui/dihapus.')),
        );
      }
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    }
  }
}

class _PackageCard extends StatelessWidget {
  const _PackageCard({
    required this.package,
    required this.isCaregiver,
    required this.onEdit,
    required this.onDelete,
  });

  final PackageModel package;
  final bool isCaregiver;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: package.isActive ? AppColors.mint : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.inventory_2_rounded,
              color: package.isActive
                  ? AppColors.emerald
                  : AppColors.secondaryText,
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
                        package.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    StatusBadge(
                      label: package.isActive ? package.durationLabel : 'Nonaktif',
                      tone: package.isActive
                          ? StatusBadgeTone.success
                          : StatusBadgeTone.neutral,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  package.ageGroup,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${package.formattedPrice} ${package.durationUnit}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.forestGreen,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (package.description != null &&
                    package.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    package.description!,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                if (isCaregiver) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      OutlinedButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_rounded, size: 16),
                        label: const Text('Ubah'),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: onDelete,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 16,
                          color: Colors.redAccent,
                        ),
                        label: const Text(
                          'Hapus',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
