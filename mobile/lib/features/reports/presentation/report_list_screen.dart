import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../routing/app_router.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/development_report_model.dart';
import '../providers/report_provider.dart';

class ReportListScreen extends ConsumerWidget {
  const ReportListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final activeFilter = ref.watch(reportStatusFilterProvider);
    final reportsAsync = ref.watch(reportsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: isCaregiver
          ? FloatingActionButton.extended(
              onPressed: () => context.push(AppRoutes.reportNew),
              backgroundColor: AppColors.emerald,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Susun Laporan'),
            )
          : null,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Laporan Perkembangan',
            subtitle: isCaregiver
                ? 'Susun & terbitkan laporan perkembangan semester (KPSP)'
                : 'Laporan perkembangan anak per semester (6 bulan)',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          if (isCaregiver)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Row(
                children: [
                  _FilterChip(
                    label: 'Semua',
                    selected: activeFilter == 'all',
                    onTap: () => ref
                        .read(reportStatusFilterProvider.notifier)
                        .setFilter('all'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Draft',
                    selected: activeFilter == 'draft',
                    onTap: () => ref
                        .read(reportStatusFilterProvider.notifier)
                        .setFilter('draft'),
                  ),
                  const SizedBox(width: 8),
                  _FilterChip(
                    label: 'Terbit',
                    selected: activeFilter == 'published',
                    onTap: () => ref
                        .read(reportStatusFilterProvider.notifier)
                        .setFilter('published'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => ref.invalidate(reportsProvider),
              child: reportsAsync.when(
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
                            onPressed: () => ref.invalidate(reportsProvider),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                data: (reports) {
                  if (reports.isEmpty) {
                    return ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        BentoCard(
                          child: Text(
                            isCaregiver
                                ? 'Belum ada laporan perkembangan semester. Tekan "Susun Laporan" untuk membuat baru.'
                                : 'Belum ada laporan perkembangan semester yang diterbitkan.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                    itemCount: reports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _ReportCard(
                      report: reports[index],
                    ),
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

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.report});

  final DevelopmentReportModel report;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      onTap: () => context.push('/reports/${report.id}'),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: report.isPublished ? AppColors.mint : AppColors.creamOrange,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.menu_book_rounded,
              color:
                  report.isPublished ? AppColors.emerald : AppColors.warmOrange,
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
                        report.childName ?? 'Anak #${report.childId}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    StatusBadge(
                      label: report.statusLabel,
                      tone: report.isPublished
                          ? StatusBadgeTone.success
                          : StatusBadgeTone.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${report.semesterLabel} · ${report.academicYear}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Usia saat penilaian: ${report.ageLabel}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText),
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
      selectedColor: AppColors.mint,
      labelStyle: TextStyle(
        color: selected ? AppColors.forestGreen : AppColors.secondaryText,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: selected ? AppColors.emerald : AppColors.border,
      ),
      onSelected: (_) => onTap(),
    );
  }
}
