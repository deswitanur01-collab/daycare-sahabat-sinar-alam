import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/errors/api_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../children/providers/child_provider.dart';
import '../data/models/development_report_model.dart';
import '../data/repositories/report_repository.dart';
import '../providers/report_provider.dart';

class ReportFormScreen extends ConsumerStatefulWidget {
  const ReportFormScreen({super.key, this.existingReport});

  final DevelopmentReportModel? existingReport;

  @override
  ConsumerState<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends ConsumerState<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _academicYearCtrl;
  late final TextEditingController _ageMonthsCtrl;
  late final TextEditingController _fineMotorCtrl;
  late final TextEditingController _grossMotorCtrl;
  late final TextEditingController _languageCtrl;
  late final TextEditingController _socialCtrl;
  late final TextEditingController _conclusionCtrl;
  late final TextEditingController _recommendationCtrl;

  int? _selectedChildId;
  late String _semester;
  bool _submitting = false;

  bool get _isEditing => widget.existingReport != null;

  @override
  void initState() {
    super.initState();
    final r = widget.existingReport;
    _selectedChildId = r?.childId;
    _semester = r?.semester ?? 'ganjil';
    _academicYearCtrl = TextEditingController(
      text: r?.academicYear ?? '2026/2027',
    );
    _ageMonthsCtrl = TextEditingController(
      text: r?.ageInMonths?.toString() ?? '',
    );
    _fineMotorCtrl = TextEditingController(text: r?.fineMotorNotes ?? '');
    _grossMotorCtrl = TextEditingController(text: r?.grossMotorNotes ?? '');
    _languageCtrl = TextEditingController(text: r?.languageSpeechNotes ?? '');
    _socialCtrl =
        TextEditingController(text: r?.socialIndependenceNotes ?? '');
    _conclusionCtrl = TextEditingController(text: r?.conclusion ?? '');
    _recommendationCtrl = TextEditingController(text: r?.recommendation ?? '');
  }

  @override
  void dispose() {
    _academicYearCtrl.dispose();
    _ageMonthsCtrl.dispose();
    _fineMotorCtrl.dispose();
    _grossMotorCtrl.dispose();
    _languageCtrl.dispose();
    _socialCtrl.dispose();
    _conclusionCtrl.dispose();
    _recommendationCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool publishAfterSave}) async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEditing && _selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih anak terlebih dahulu.')),
      );
      return;
    }

    setState(() => _submitting = true);
    final repo = ref.read(reportRepositoryProvider);

    try {
      final ageMonths = int.tryParse(_ageMonthsCtrl.text.trim());
      DevelopmentReportModel saved;

      if (_isEditing) {
        saved = await repo.updateReport(
          widget.existingReport!.id,
          ageInMonths: ageMonths,
          fineMotorNotes: _fineMotorCtrl.text.trim(),
          grossMotorNotes: _grossMotorCtrl.text.trim(),
          languageSpeechNotes: _languageCtrl.text.trim(),
          socialIndependenceNotes: _socialCtrl.text.trim(),
          conclusion: _conclusionCtrl.text.trim(),
          recommendation: _recommendationCtrl.text.trim(),
        );
      } else {
        saved = await repo.createReport(
          childId: _selectedChildId!,
          semester: _semester,
          academicYear: _academicYearCtrl.text.trim(),
          ageInMonths: ageMonths,
          fineMotorNotes: _fineMotorCtrl.text.trim(),
          grossMotorNotes: _grossMotorCtrl.text.trim(),
          languageSpeechNotes: _languageCtrl.text.trim(),
          socialIndependenceNotes: _socialCtrl.text.trim(),
          conclusion: _conclusionCtrl.text.trim(),
          recommendation: _recommendationCtrl.text.trim(),
        );
      }

      if (publishAfterSave && saved.isDraft) {
        await repo.publishReport(saved.id);
      }

      ref.invalidate(reportsProvider);
      ref.invalidate(reportDetailProvider(saved.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              publishAfterSave
                  ? 'Laporan perkembangan berhasil disimpan dan diterbitkan.'
                  : 'Draft laporan perkembangan berhasil disimpan.',
            ),
          ),
        );
        Navigator.of(context).pop();
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final childrenAsync = ref.watch(childrenListProvider(null));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          CurvedGreenHeader(
            title: _isEditing
                ? 'Ubah Laporan Semester'
                : 'Susun Laporan Semester',
            subtitle: 'Penilaian 4 aspek KPSP, kesimpulan, dan saran',
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Identitas Laporan',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          if (_isEditing)
                            TextFormField(
                              initialValue: widget.existingReport!.childName ??
                                  'Anak #${widget.existingReport!.childId}',
                              readOnly: true,
                              decoration:
                                  const InputDecoration(labelText: 'Nama Anak'),
                            )
                          else
                            childrenAsync.when(
                              loading: () => const LinearProgressIndicator(),
                              error: (err, _) => Text(
                                'Gagal memuat anak: $err',
                                style: const TextStyle(color: Colors.redAccent),
                              ),
                              data: (children) => DropdownButtonFormField<int>(
                                initialValue: _selectedChildId,
                                isExpanded: true,
                                decoration: const InputDecoration(
                                  labelText: 'Pilih Anak',
                                ),
                                items: children
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c.id,
                                        child: Text(c.fullName),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (v) =>
                                    setState(() => _selectedChildId = v),
                                validator: (v) =>
                                    v == null ? 'Anak wajib dipilih.' : null,
                              ),
                            ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  initialValue: _semester,
                                  decoration: const InputDecoration(
                                    labelText: 'Semester',
                                  ),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'ganjil',
                                      child: Text('Ganjil'),
                                    ),
                                    DropdownMenuItem(
                                      value: 'genap',
                                      child: Text('Genap'),
                                    ),
                                  ],
                                  onChanged: _isEditing
                                      ? null
                                      : (v) {
                                          if (v != null) {
                                            setState(() => _semester = v);
                                          }
                                        },
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _academicYearCtrl,
                                  readOnly: _isEditing,
                                  decoration: const InputDecoration(
                                    labelText: 'Tahun Ajaran',
                                    hintText: '2026/2027',
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Wajib diisi.'
                                          : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _ageMonthsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Usia Anak (bulan, opsional)',
                              hintText: 'Otomatis dari tanggal lahir jika kosong',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Penilaian 4 Aspek KPSP',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _fineMotorCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Motorik Halus',
                              hintText: 'Contoh: Mampu memegang pensil dan menggambar.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Catatan motorik halus wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _grossMotorCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Motorik Kasar',
                              hintText: 'Contoh: Mampu berlari dan menyeimbangkan tubuh.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Catatan motorik kasar wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _languageCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Bahasa dan Bicara',
                              hintText: 'Contoh: Mampu menceritakan kembali dongeng sederhana.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Catatan bahasa dan bicara wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _socialCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Sosialisasi dan Kemandirian',
                              hintText: 'Contoh: Mulai makan dan minum sendiri dengan rapi.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Catatan sosialisasi & kemandirian wajib diisi.'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    BentoCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Kesimpulan & Saran',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _conclusionCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Kesimpulan',
                              hintText: 'Perkembangan sesuai tahapan usia.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Kesimpulan wajib diisi.'
                                : null,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _recommendationCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Saran Stimulasi',
                              hintText: 'Lanjutkan stimulasi rutin di rumah bersama orang tua.',
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Saran stimulasi wajib diisi.'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _submitting
                                ? null
                                : () => _submit(publishAfterSave: false),
                            child: Text(_isEditing ? 'Simpan Perubahan' : 'Simpan Draft'),
                          ),
                        ),
                        if (!_isEditing || widget.existingReport!.isDraft) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitting
                                  ? null
                                  : () => _submit(publishAfterSave: true),
                              child: _submitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Simpan & Terbitkan'),
                            ),
                          ),
                        ],
                      ],
                    ),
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
