import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../../children/providers/child_provider.dart';
import '../data/models/attendance_model.dart';
import '../data/repositories/attendance_repository.dart';
import '../providers/attendance_provider.dart';

class AttendanceScreen extends ConsumerStatefulWidget {
  const AttendanceScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends ConsumerState<AttendanceScreen> {
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  String _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return '-';
    final parsed = DateTime.tryParse(iso)?.toLocal();
    if (parsed == null) return iso;
    return DateFormat('HH:mm').format(parsed);
  }

  Future<void> _pickDate() async {
    final initial = DateTime.tryParse(_selectedDate) ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) {
      setState(() => _selectedDate = DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  Future<void> _showCheckInDialog() async {
    final children = await ref.read(childrenListProvider(null).future);
    final activeChildren =
        children.where((c) => c.status == 'active').toList();

    if (!mounted) return;
    if (activeChildren.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Belum ada anak berstatus aktif.')),
      );
      return;
    }

    int? selectedChildId = activeChildren.first.id;
    final notesController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Jam Masuk'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              initialValue: selectedChildId,
              decoration: const InputDecoration(labelText: 'Pilih Anak'),
              items: activeChildren
                  .map((c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.fullName),
                      ))
                  .toList(),
              onChanged: (v) => selectedChildId = v,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Catat Masuk'),
          ),
        ],
      ),
    );

    if (confirmed == true && selectedChildId != null) {
      try {
        await ref.read(attendanceRepositoryProvider).checkIn(
              childId: selectedChildId!,
              notes: notesController.text,
            );
        ref.invalidate(attendanceListProvider(_selectedDate));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    }
    notesController.dispose();
  }

  Future<void> _showCheckOutDialog(AttendanceModel item) async {
    final pickerController = TextEditingController();
    final notesController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Catat Jam Jemput (${item.child?.fullName ?? "Anak"})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pickerController,
              decoration: const InputDecoration(
                labelText: 'Nama Penjemput',
                hintText: 'Contoh: Ibu / Ayah',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(labelText: 'Catatan (Opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Catat Jemput'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final updated = await ref.read(attendanceRepositoryProvider).checkOut(
              attendanceId: item.id,
              pickedUpBy: pickerController.text,
              notes: notesController.text,
            );
        ref.invalidate(attendanceListProvider(_selectedDate));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              updated.isLatePickup
                  ? 'Jam jemput dicatat (Terlambat ${updated.lateMinutes} menit > 17:00).'
                  : 'Jam jemput dicatat tepat waktu.',
            ),
            backgroundColor:
                updated.isLatePickup ? AppColors.warmOrange : AppColors.emerald,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    }
    pickerController.dispose();
    notesController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final asyncAttendances = ref.watch(attendanceListProvider(_selectedDate));

    final body = Column(
      children: [
        CurvedGreenHeader(
          title: 'Kehadiran Anak',
          subtitle: 'Batas penjemputan maksimal pukul 17:00',
          trailing: widget.embedded
              ? null
              : IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.white),
                ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
          child: Row(
            children: [
              Expanded(
                child: BentoCard(
                  onTap: _pickDate,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 18, color: AppColors.emerald),
                      const SizedBox(width: 10),
                      Text(
                        'Tanggal: $_selectedDate',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              if (isCaregiver) ...[
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: _showCheckInDialog,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.login_rounded, size: 18),
                  label: const Text('Masuk'),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: asyncAttendances.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) => Center(child: Text(err.toString())),
            data: (items) {
              if (items.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: BentoCard(
                      child: Text('Belum ada catatan kehadiran pada tanggal ini.'),
                    ),
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(attendanceListProvider(_selectedDate)),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                      20, 8, 20, widget.embedded ? 100 : 24),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final (badgeLabel, tone) = !item.isCheckedOut
                        ? ('Di Daycare', StatusBadgeTone.neutral)
                        : item.isLatePickup
                            ? (
                                'Terlambat ${item.lateMinutes}m',
                                StatusBadgeTone.warning
                              )
                            : ('Tepat Waktu', StatusBadgeTone.success);

                    return BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.child?.fullName ?? 'Anak #${item.childId}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              StatusBadge(label: badgeLabel, tone: tone),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Text(
                                'Masuk: ${_formatTime(item.checkInAt)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(width: 16),
                              Text(
                                'Jemput: ${_formatTime(item.checkOutAt)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                          if (item.pickedUpBy != null &&
                              item.pickedUpBy!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                'Dijemput oleh: ${item.pickedUpBy}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          if (isCaregiver && !item.isCheckedOut) ...[
                            const SizedBox(height: 12),
                            OutlinedButton.icon(
                              onPressed: () => _showCheckOutDialog(item),
                              icon: const Icon(Icons.logout_rounded, size: 18),
                              label: const Text('Catat Jam Jemput'),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );

    if (widget.embedded) return body;
    return Scaffold(body: body);
  }
}
