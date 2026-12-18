import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/bento_card.dart';
import '../../../shared/widgets/curved_green_header.dart';
import '../../packages/providers/package_provider.dart';
import '../data/models/child_registration_model.dart';
import '../data/repositories/registration_repository.dart';
import '../providers/registration_provider.dart';

class RegistrationFormScreen extends ConsumerStatefulWidget {
  const RegistrationFormScreen({super.key, this.existingRegistration});

  final ChildRegistrationModel? existingRegistration;

  @override
  ConsumerState<RegistrationFormScreen> createState() =>
      _RegistrationFormScreenState();
}

class _RegistrationFormScreenState
    extends ConsumerState<RegistrationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;
  late final TextEditingController _birthPlaceController;
  late final TextEditingController _birthDateController;
  late final TextEditingController _allergiesController;
  late final TextEditingController _notesController;

  int? _selectedPackageId;
  String _gender = 'L';
  String? _kkPath;
  String? _kkName;
  String? _aktaPath;
  String? _aktaName;
  bool _submitting = false;
  String? _errorMessage;

  bool get _isResubmit => widget.existingRegistration != null;

  @override
  void initState() {
    super.initState();
    final reg = widget.existingRegistration;
    _nameController = TextEditingController(text: reg?.childName ?? '');
    _nicknameController = TextEditingController(text: reg?.nickname ?? '');
    _birthPlaceController = TextEditingController(text: reg?.birthPlace ?? '');
    _birthDateController = TextEditingController(text: reg?.birthDate ?? '');
    _allergiesController = TextEditingController(text: reg?.allergies ?? '');
    _notesController = TextEditingController(text: reg?.specialNotes ?? '');
    _selectedPackageId = reg?.packageId;
    _gender = reg?.gender ?? 'L';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    _birthPlaceController.dispose();
    _birthDateController.dispose();
    _allergiesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2023, 1, 1),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      final y = picked.year.toString().padLeft(4, '0');
      final m = picked.month.toString().padLeft(2, '0');
      final d = picked.day.toString().padLeft(2, '0');
      _birthDateController.text = '$y-$m-$d';
    }
  }

  Future<void> _pickFile({required bool isKk}) async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result == null || result.isEmpty) return;
    final file = result.first;
    if (file.path == null) return;

    setState(() {
      if (isKk) {
        _kkPath = file.path;
        _kkName = file.name;
      } else {
        _aktaPath = file.path;
        _aktaName = file.name;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_isResubmit && (_kkPath == null || _aktaPath == null)) {
      setState(() {
        _errorMessage = 'Foto/PDF Kartu Keluarga dan Akta Kelahiran wajib diunggah.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final repo = ref.read(registrationRepositoryProvider);
      if (_isResubmit) {
        await repo.resubmitRegistration(
          id: widget.existingRegistration!.id,
          packageId: _selectedPackageId!,
          childName: _nameController.text,
          nickname: _nicknameController.text,
          gender: _gender,
          birthPlace: _birthPlaceController.text,
          birthDate: _birthDateController.text,
          allergies: _allergiesController.text,
          specialNotes: _notesController.text,
          kkFilePath: _kkPath,
          birthCertFilePath: _aktaPath,
        );
      } else {
        await repo.submitRegistration(
          packageId: _selectedPackageId!,
          childName: _nameController.text,
          nickname: _nicknameController.text,
          gender: _gender,
          birthPlace: _birthPlaceController.text,
          birthDate: _birthDateController.text,
          allergies: _allergiesController.text,
          specialNotes: _notesController.text,
          kkFilePath: _kkPath!,
          birthCertFilePath: _aktaPath!,
        );
      }

      ref.invalidate(registrationListProvider(null));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pendaftaran anak berhasil dikirim.'),
          backgroundColor: AppColors.emerald,
        ),
      );
      context.pop();
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(activePackagesProvider);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            CurvedGreenHeader(
              title: _isResubmit ? 'Perbaiki Pendaftaran' : 'Pendaftaran Anak Baru',
              subtitle: 'Lengkapi biodata anak dan unggah dokumen KK & Akta',
              trailing: IconButton(
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.white),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: BentoCard(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_errorMessage != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dangerSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(color: AppColors.danger, fontSize: 13),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      packagesAsync.when(
                        loading: () => const LinearProgressIndicator(),
                        error: (e, _) => Text('Gagal memuat paket: $e'),
                        data: (packages) => DropdownButtonFormField<int>(
                          initialValue: _selectedPackageId,
                          decoration: const InputDecoration(
                            labelText: 'Pilih Paket Layanan *',
                            prefixIcon: Icon(Icons.inventory_2_outlined),
                          ),
                          items: packages
                              .map((p) => DropdownMenuItem(
                                    value: p.id,
                                    child: Text('${p.name} (${p.ageGroup})'),
                                  ))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedPackageId = v),
                          validator: (v) =>
                              v == null ? 'Paket layanan wajib dipilih.' : null,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap Anak *',
                          prefixIcon: Icon(Icons.child_care_rounded),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Nama lengkap anak wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _nicknameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Panggilan',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _gender,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Kelamin *',
                          prefixIcon: Icon(Icons.wc_rounded),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'L', child: Text('Laki-laki')),
                          DropdownMenuItem(value: 'P', child: Text('Perempuan')),
                        ],
                        onChanged: (v) => setState(() => _gender = v ?? 'L'),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _birthPlaceController,
                        decoration: const InputDecoration(
                          labelText: 'Tempat Lahir',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _birthDateController,
                        readOnly: true,
                        onTap: _pickBirthDate,
                        decoration: const InputDecoration(
                          labelText: 'Tanggal Lahir *',
                          hintText: 'YYYY-MM-DD',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                        validator: (v) => v == null || v.trim().isEmpty
                            ? 'Tanggal lahir wajib diisi.'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _allergiesController,
                        decoration: const InputDecoration(
                          labelText: 'Riwayat Alergi (Opsional)',
                          prefixIcon: Icon(Icons.medical_information_outlined),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _notesController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Khusus (Opsional)',
                          prefixIcon: Icon(Icons.notes_rounded),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Dokumen Persyaratan (JPG, PNG, atau PDF)',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _pickFile(isKk: true),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(
                          _kkName ??
                              (_isResubmit
                                  ? 'Ganti Kartu Keluarga (Opsional)'
                                  : 'Unggah Kartu Keluarga (KK) *'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => _pickFile(isKk: false),
                        icon: const Icon(Icons.upload_file_rounded),
                        label: Text(
                          _aktaName ??
                              (_isResubmit
                                  ? 'Ganti Akta Kelahiran (Opsional)'
                                  : 'Unggah Akta Kelahiran *'),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _submitting ? null : _submit,
                        child: _submitting
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(_isResubmit
                                ? 'Kirim Ulang Pendaftaran'
                                : 'Kirim Pendaftaran'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
