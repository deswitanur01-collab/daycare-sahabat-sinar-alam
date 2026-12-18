import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../providers/history_provider.dart';

class ChildHistoryScreen extends ConsumerStatefulWidget {
  const ChildHistoryScreen({super.key, required this.childId});

  final int childId;

  @override
  ConsumerState<ChildHistoryScreen> createState() => _ChildHistoryScreenState();
}

class _ChildHistoryScreenState extends ConsumerState<ChildHistoryScreen> {
  String _period = 'monthly';

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(
      childHistoryProvider((childId: widget.childId, period: _period)),
    );

    return Scaffold(
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Riwayat & Pemantauan',
            subtitle: 'Rekap kehadiran, aktivitas, kondisi, dan media',
            trailing: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(
              children: [
                _PeriodChip(
                  label: 'Harian',
                  selected: _period == 'daily',
                  onTap: () => setState(() => _period = 'daily'),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Mingguan',
                  selected: _period == 'weekly',
                  onTap: () => setState(() => _period = 'weekly'),
                ),
                const SizedBox(width: 8),
                _PeriodChip(
                  label: 'Bulanan',
                  selected: _period == 'monthly',
                  onTap: () => setState(() => _period = 'monthly'),
                ),
              ],
            ),
          ),
          Expanded(
            child: historyAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text(err.toString())),
              data: (history) => ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  BentoCard(
                    backgroundColor: AppColors.mint,
                    borderColor: AppColors.lightMint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(history.child.fullName,
                            style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Periode: ${history.startDate} s/d ${history.endDate}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _SectionSummary(
                    title: 'Kehadiran (${history.attendances.length})',
                    emptyText: 'Tidak ada catatan kehadiran.',
                    children: history.attendances
                        .map((a) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(a.attendanceDate),
                              trailing: StatusBadge(
                                label: a.isLatePickup
                                    ? 'Terlambat ${a.lateMinutes}m'
                                    : (a.isCheckedOut
                                        ? 'Tepat Waktu'
                                        : 'Di Daycare'),
                                tone: a.isLatePickup
                                    ? StatusBadgeTone.warning
                                    : StatusBadgeTone.success,
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  _SectionSummary(
                    title: 'Aktivitas (${history.activities.length})',
                    emptyText: 'Tidak ada aktivitas.',
                    children: history.activities
                        .map((act) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text(act.title),
                              subtitle: Text(
                                  '${act.activityDate} ${act.activityTime} • ${act.category}'),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  _SectionSummary(
                    title: 'Kondisi Anak (${history.conditions.length})',
                    emptyText: 'Tidak ada catatan kondisi.',
                    children: history.conditions
                        .map((c) => ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              title: Text('${c.recordedDate} • ${c.healthStatus}'),
                              subtitle: Text(
                                  'Sarapan: ${c.breakfast ?? '-'} | BAB: ${c.bowelMovement ?? '-'} | Susu: ${c.milkIntake ?? '-'}'),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({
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

class _SectionSummary extends StatelessWidget {
  const _SectionSummary({
    required this.title,
    required this.emptyText,
    required this.children,
  });

  final String title;
  final String emptyText;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const Divider(height: 16),
          if (children.isEmpty)
            Text(emptyText, style: Theme.of(context).textTheme.bodySmall)
          else
            ...children,
        ],
      ),
    );
  }
}
