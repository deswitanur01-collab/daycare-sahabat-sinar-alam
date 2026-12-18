import 'package:file_picker/file_picker.dart';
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
import '../../conditions/data/repositories/condition_repository.dart';
import '../../conditions/providers/condition_provider.dart';
import '../../media/data/repositories/media_repository.dart';
import '../../media/providers/media_provider.dart';
import '../data/repositories/activity_repository.dart';
import '../providers/activity_provider.dart';

class DailyMonitoringHubScreen extends ConsumerStatefulWidget {
  const DailyMonitoringHubScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<DailyMonitoringHubScreen> createState() =>
      _DailyMonitoringHubScreenState();
}

class _DailyMonitoringHubScreenState
    extends ConsumerState<DailyMonitoringHubScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _selectedDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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

  Future<void> _showAddActivityDialog() async {
    final children = await ref.read(childrenListProvider(null).future);
    final activeChildren =
        children.where((c) => c.status == 'active').toList();
    if (!mounted) return;

    bool isShared = true;
    int? selectedChildId =
        activeChildren.isNotEmpty ? activeChildren.first.id : null;
    final categoryCtrl = TextEditingController(text: 'Bermain');
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final timeCtrl = TextEditingController(
      text: DateFormat('HH:mm').format(DateTime.now()),
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Catat Aktivitas Harian'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aktivitas Bersama'),
                  value: isShared,
                  onChanged: (v) => setDialogState(() => isShared = v),
                ),
                if (!isShared && activeChildren.isNotEmpty) ...[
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
                  const SizedBox(height: 10),
                ],
                TextField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Jam (HH:mm)',
                    hintText: '09:30',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: categoryCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    hintText: 'Makan / Tidur / Belajar / Bermain',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Kegiatan *'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Keterangan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      try {
        await ref.read(activityRepositoryProvider).createActivity(
              childId: isShared ? null : selectedChildId,
              activityDate: _selectedDate,
              activityTime: timeCtrl.text.trim(),
              category: categoryCtrl.text.trim(),
              title: titleCtrl.text.trim(),
              description: descCtrl.text.trim(),
              isShared: isShared,
            );
        ref.invalidate(activityListProvider(_selectedDate));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    }

    categoryCtrl.dispose();
    titleCtrl.dispose();
    descCtrl.dispose();
    timeCtrl.dispose();
  }

  Future<void> _showAddConditionDialog() async {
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

    int selectedChildId = activeChildren.first.id;
    final breakfastCtrl = TextEditingController();
    final babCtrl = TextEditingController();
    final milkCtrl = TextEditingController();
    final healthCtrl = TextEditingController(text: 'Sehat');
    final notesCtrl = TextEditingController();

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Catat Kondisi Anak'),
        content: SingleChildScrollView(
          child: Column(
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
                onChanged: (v) {
                  if (v != null) selectedChildId = v;
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: healthCtrl,
                decoration: const InputDecoration(labelText: 'Kondisi Umum *'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: breakfastCtrl,
                decoration: const InputDecoration(labelText: 'Sarapan'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: babCtrl,
                decoration: const InputDecoration(labelText: 'Buang Air Besar (BAB)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: milkCtrl,
                decoration: const InputDecoration(labelText: 'Minum Susu'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                    labelText: 'Catatan Khusus (Pribadi)'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (healthCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (saved == true) {
      try {
        await ref.read(conditionRepositoryProvider).createCondition(
              childId: selectedChildId,
              recordedDate: _selectedDate,
              healthStatus: healthCtrl.text.trim(),
              breakfast: breakfastCtrl.text,
              bowelMovement: babCtrl.text,
              milkIntake: milkCtrl.text,
              privateNotes: notesCtrl.text,
            );
        ref.invalidate(conditionListProvider(_selectedDate));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    }

    breakfastCtrl.dispose();
    babCtrl.dispose();
    milkCtrl.dispose();
    healthCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _showUploadMediaDialog() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov'],
    );
    if (result == null || result.isEmpty) return;
    final file = result.first;
    if (file.path == null || !mounted) return;

    final children = await ref.read(childrenListProvider(null).future);
    final activeChildren =
        children.where((c) => c.status == 'active').toList();
    if (!mounted) return;

    int? selectedChildId;
    final captionCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Unggah Foto / Video'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('File: ${file.name}', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 12),
            DropdownButtonFormField<int?>(
              initialValue: selectedChildId,
              decoration: const InputDecoration(
                labelText: 'Tautkan ke Anak (Opsional)',
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Kegiatan Bersama (Semua Orang Tua)'),
                ),
                ...activeChildren.map((c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(c.fullName),
                    )),
              ],
              onChanged: (v) => selectedChildId = v,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: captionCtrl,
              decoration: const InputDecoration(labelText: 'Keterangan / Caption'),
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
            child: const Text('Unggah'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await ref.read(mediaRepositoryProvider).uploadMedia(
              childId: selectedChildId,
              filePath: file.path!,
              caption: captionCtrl.text,
              capturedDate: _selectedDate,
            );
        ref.invalidate(mediaListProvider(_selectedDate));
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: AppColors.danger),
        );
      }
    }
    captionCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCaregiver = ref.watch(authSessionProvider).isHeadCaregiver;

    final body = Column(
      children: [
        CurvedGreenHeader(
          title: 'Aktivitas & Kondisi Anak',
          subtitle: 'Kegiatan harian, sarapan/BAB/susu, dan galeri media',
          trailing: widget.embedded
              ? null
              : IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded,
                      color: AppColors.white),
                ),
          bottomWidget: TabBar(
            controller: _tabController,
            indicatorColor: AppColors.warmOrange,
            labelColor: AppColors.white,
            unselectedLabelColor: AppColors.white.withValues(alpha: 0.75),
            tabs: const [
              Tab(text: 'Aktivitas'),
              Tab(text: 'Kondisi'),
              Tab(text: 'Media'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: Row(
            children: [
              Expanded(
                child: BentoCard(
                  onTap: _pickDate,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 18, color: AppColors.emerald),
                      const SizedBox(width: 8),
                      Text('Tanggal: $_selectedDate'),
                    ],
                  ),
                ),
              ),
              if (isCaregiver) ...[
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  onPressed: switch (_tabController.index) {
                    0 => _showAddActivityDialog,
                    1 => _showAddConditionDialog,
                    _ => _showUploadMediaDialog,
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                  ),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(switch (_tabController.index) {
                    0 => 'Aktivitas',
                    1 => 'Kondisi',
                    _ => 'Unggah',
                  }),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _ActivitiesTab(date: _selectedDate, embedded: widget.embedded),
              _ConditionsTab(date: _selectedDate, embedded: widget.embedded),
              _MediaTab(date: _selectedDate, embedded: widget.embedded),
            ],
          ),
        ),
      ],
    );

    if (widget.embedded) return body;
    return Scaffold(body: body);
  }
}

class _ActivitiesTab extends ConsumerWidget {
  const _ActivitiesTab({required this.date, required this.embedded});

  final String date;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(activityListProvider(date));
    return asyncData.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: BentoCard(
                child: Text('Belum ada aktivitas tercatat pada tanggal ini.'),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(20, 8, 20, embedded ? 100 : 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            return BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: '${item.activityTime} • ${item.category}',
                        tone: StatusBadgeTone.success,
                      ),
                      const Spacer(),
                      StatusBadge(
                        label: item.isShared
                            ? 'Bersama'
                            : (item.child?.fullName ?? 'Individu'),
                        tone: item.isShared
                            ? StatusBadgeTone.neutral
                            : StatusBadgeTone.warning,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(item.title,
                      style: Theme.of(context).textTheme.titleMedium),
                  if (item.description != null && item.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(item.description!,
                          style: Theme.of(context).textTheme.bodySmall),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _ConditionsTab extends ConsumerWidget {
  const _ConditionsTab({required this.date, required this.embedded});

  final String date;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncData = ref.watch(conditionListProvider(date));
    return asyncData.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: BentoCard(
                child: Text('Belum ada catatan kondisi anak pada tanggal ini.'),
              ),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(20, 8, 20, embedded ? 100 : 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            return BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.child?.fullName ?? 'Anak #${item.childId}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      StatusBadge(
                        label: item.healthStatus,
                        tone: StatusBadgeTone.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (item.breakfast != null)
                    Text('Sarapan: ${item.breakfast}',
                        style: Theme.of(context).textTheme.bodySmall),
                  if (item.bowelMovement != null)
                    Text('BAB: ${item.bowelMovement}',
                        style: Theme.of(context).textTheme.bodySmall),
                  if (item.milkIntake != null)
                    Text('Minum Susu: ${item.milkIntake}',
                        style: Theme.of(context).textTheme.bodySmall),
                  if (item.privateNotes != null &&
                      item.privateNotes!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.mint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Catatan Pribadi: ${item.privateNotes}',
                        style: const TextStyle(
                            color: AppColors.forestGreen, fontSize: 12),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MediaTab extends ConsumerWidget {
  const _MediaTab({required this.date, required this.embedded});

  final String date;
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMedia = ref.watch(mediaListProvider(date));
    final tokenAsync = ref.watch(mediaAuthTokenProvider);

    return asyncMedia.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(e.toString())),
      data: (items) {
        if (items.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: BentoCard(
                child: Text('Belum ada foto atau video pada tanggal ini.'),
              ),
            ),
          );
        }

        final token = tokenAsync.asData?.value;

        return ListView.separated(
          padding: EdgeInsets.fromLTRB(20, 8, 20, embedded ? 100 : 24),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final media = items[index];
            return BentoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusBadge(
                        label: media.isImage ? 'Foto' : 'Video',
                        tone: media.isImage
                            ? StatusBadgeTone.success
                            : StatusBadgeTone.warning,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        media.child?.fullName ?? 'Kegiatan Bersama',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (media.isImage && token != null && media.streamUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        media.streamUrl,
                        headers: {'Authorization': 'Bearer $token'},
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          height: 120,
                          color: AppColors.background,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    )
                  else
                    Container(
                      height: 88,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.creamOrange,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_circle_outline_rounded,
                              color: AppColors.warmOrange, size: 32),
                          SizedBox(width: 8),
                          Text('Video Kegiatan Anak'),
                        ],
                      ),
                    ),
                  if (media.caption != null && media.caption!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(media.caption!,
                        style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }
}
