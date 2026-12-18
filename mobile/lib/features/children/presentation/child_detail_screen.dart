import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/child_model.dart';
import '../data/repositories/child_repository.dart';
import '../providers/child_provider.dart';

class ChildDetailScreen extends ConsumerStatefulWidget {
  const ChildDetailScreen({super.key, required this.childId});

  final int childId;

  @override
  ConsumerState<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends ConsumerState<ChildDetailScreen> {
  Future<void> _showEditDialog(ChildModel child) async {
    final nicknameController = TextEditingController(text: child.nickname ?? '');
    final allergiesController =
        TextEditingController(text: child.allergies ?? '');
    final notesController =
        TextEditingController(text: child.specialNotes ?? '');
    String status = child.status;
    final isCaregiver = ref.read(authSessionProvider).isHeadCaregiver;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Perbarui Data Anak'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nicknameController,
                decoration: const InputDecoration(labelText: 'Nama Panggilan'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: allergiesController,
                decoration: const InputDecoration(labelText: 'Alergi'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Catatan Khusus'),
              ),
              if (isCaregiver) ...[
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status Anak'),
                  items: const [
                    DropdownMenuItem(value: 'active', child: Text('Aktif')),
                    DropdownMenuItem(value: 'inactive', child: Text('Nonaktif')),
                    DropdownMenuItem(value: 'graduated', child: Text('Lulus')),
                  ],
                  onChanged: (v) => status = v ?? status,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true) {
      await ref.read(childRepositoryProvider).updateChild(child.id, {
        'nickname': nicknameController.text.trim(),
        'allergies': allergiesController.text.trim(),
        'special_notes': notesController.text.trim(),
        if (isCaregiver) 'status': status,
      });
      ref.invalidate(childDetailProvider(child.id));
      ref.invalidate(childrenListProvider(null));
    }

    nicknameController.dispose();
    allergiesController.dispose();
    notesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(childDetailProvider(widget.childId));

    return Scaffold(
      body: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text(err.toString())),
        data: (child) {
          final (label, tone) = switch (child.status) {
            'active' => ('Aktif', StatusBadgeTone.success),
            'graduated' => ('Lulus', StatusBadgeTone.neutral),
            _ => ('Nonaktif', StatusBadgeTone.warning),
          };

          return SingleChildScrollView(
            child: Column(
              children: [
                CurvedGreenHeader(
                  title: child.fullName,
                  subtitle: child.package?.name ?? 'Detail Anak',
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
                                Text('Biodata Anak',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium),
                                StatusBadge(label: label, tone: tone),
                              ],
                            ),
                            const Divider(height: 24),
                            _RowInfo('Nama Lengkap', child.fullName),
                            _RowInfo('Panggilan', child.nickname ?? '-'),
                            _RowInfo('Jenis Kelamin',
                                child.gender == 'L' ? 'Laki-laki' : 'Perempuan'),
                            _RowInfo('Tempat, Tgl Lahir',
                                '${child.birthPlace ?? '-'}, ${child.birthDate}'),
                            _RowInfo('Alergi', child.allergies ?? '-'),
                            _RowInfo('Catatan Khusus', child.specialNotes ?? '-'),
                            if (child.parent != null)
                              _RowInfo('Orang Tua / Wali',
                                  '${child.parent!.name} (${child.parent!.phone})'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _showEditDialog(child),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Perbarui Biodata'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.push('/children/${child.id}/history'),
                        icon: const Icon(Icons.history_rounded),
                        label: const Text('Lihat Riwayat & Pemantauan'),
                      ),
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

class _RowInfo extends StatelessWidget {
  const _RowInfo(this.label, this.value);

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
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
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
