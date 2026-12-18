import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../auth/providers/auth_state_provider.dart';
import '../data/models/development_report_model.dart';
import '../data/repositories/report_repository.dart';
import '../providers/report_provider.dart';

class ReportDetailScreen extends ConsumerStatefulWidget {
  const ReportDetailScreen({super.key, required this.reportId});

  final int reportId;

  @override
  ConsumerState<ReportDetailScreen> createState() => _ReportDetailScreenState();
}

class _ReportDetailScreenState extends ConsumerState<ReportDetailScreen> {
  bool _publishing = false;

  Future<void> _publishReport(DevelopmentReportModel report) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terbitkan Laporan Semester'),
        content: Text(
          'Terbitkan laporan ${report.semesterLabel} (${report.academicYear}) untuk ${report.childName ?? 'anak ini'}? Setelah diterbitkan, orang tua dapat melihat laporan dan menerima notifikasi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Terbitkan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    setState(() => _publishing = true);
    try {
      await ref.read(reportRepositoryProvider).publishReport(report.id);
      ref.invalidate(reportDetailProvider(widget.reportId));
      ref.invalidate(reportsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Laporan perkembangan berhasil diterbitkan & notifikasi dikirim ke orang tua.',
            ),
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
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;
    final reportAsync = ref.watch(reportDetailProvider(widget.reportId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: 'Detail Laporan KPSP',
            subtitle: 'Evaluasi perkembangan anak per semester',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: reportAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: BentoCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          err.toString(),
                          style: const TextStyle(color: Colors.redAccent),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => ref.invalidate(
                            reportDetailProvider(widget.reportId),
                          ),
                          child: const Text('Muat Ulang'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              data: (report) => RefreshIndicator(
                onRefresh: () async =>
                    ref.invalidate(reportDetailProvider(widget.reportId)),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
                  children: [
                    BentoCard(
                      backgroundColor: AppColors.mint,
                      borderColor: AppColors.lightMint,
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.emerald,
                            child: Text(
                              (report.childName?.isNotEmpty == true
                                      ? report.childName![0]
                                      : 'A')
                                  .toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  report.childName ?? 'Anak #${report.childId}',
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                Text(
                                  '${report.semesterLabel} · ${report.academicYear}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Text(
                                  'Usia: ${report.ageLabel}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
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
                    ),
                    const SizedBox(height: 16),
                    _AspectCard(
                      icon: Icons.draw_rounded,
                      title: 'Motorik Halus',
                      content: report.fineMotorNotes,
                    ),
                    const SizedBox(height: 12),
                    _AspectCard(
                      icon: Icons.directions_run_rounded,
                      title: 'Motorik Kasar',
                      content: report.grossMotorNotes,
                    ),
                    const SizedBox(height: 12),
                    _AspectCard(
                      icon: Icons.record_voice_over_rounded,
                      title: 'Bahasa dan Bicara',
                      content: report.languageSpeechNotes,
                    ),
                    const SizedBox(height: 12),
                    _AspectCard(
                      icon: Icons.diversity_3_rounded,
                      title: 'Sosialisasi dan Kemandirian',
                      content: report.socialIndependenceNotes,
                    ),
                    const SizedBox(height: 16),
                    BentoCard(
                      backgroundColor: AppColors.creamOrange,
                      borderColor:
                          AppColors.warmOrange.withValues(alpha: 0.4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kesimpulan',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (report.conclusion?.isNotEmpty == true)
                                ? report.conclusion!
                                : 'Belum ada catatan kesimpulan.',
                          ),
                          const Divider(height: 24),
                          Text(
                            'Saran Stimulasi',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            (report.recommendation?.isNotEmpty == true)
                                ? report.recommendation!
                                : 'Belum ada saran stimulasi.',
                          ),
                        ],
                      ),
                    ),
                    if (isCaregiver) ...[
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _publishing
                                  ? null
                                  : () => context.push(
                                        '/reports/${report.id}/edit',
                                        extra: report,
                                      ),
                              icon: const Icon(Icons.edit_rounded),
                              label: const Text('Ubah Laporan'),
                            ),
                          ),
                          if (report.isDraft) ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _publishing
                                    ? null
                                    : () => _publishReport(report),
                                icon: _publishing
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.publish_rounded),
                                label: const Text('Terbitkan'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AspectCard extends StatelessWidget {
  const _AspectCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  final IconData icon;
  final String title;
  final String? content;

  @override
  Widget build(BuildContext context) {
    return BentoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.emerald, size: 20),
              const SizedBox(width: 8),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            (content?.isNotEmpty == true)
                ? content!
                : 'Belum ada catatan penilaian.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
