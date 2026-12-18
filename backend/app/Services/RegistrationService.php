<?php

namespace App\Services;

use App\Models\Child;
use App\Models\ChildRegistration;
use App\Models\Package;
use App\Models\User;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;

class RegistrationService
{
    public function __construct(private readonly NotificationService $notificationService) {}

    public function submit(
        User $parent,
        array $data,
        UploadedFile $kkDocument,
        UploadedFile $birthCertificate
    ): ChildRegistration {
        $package = Package::findOrFail($data['package_id']);
        if (! $package->is_active) {
            throw ValidationException::withMessages([
                'package_id' => ['Paket yang dipilih sedang tidak aktif.'],
            ]);
        }

        return DB::transaction(function () use ($parent, $data, $kkDocument, $birthCertificate) {
            $dir = "private/registrations/{$parent->id}";
            $kkPath = $kkDocument->store($dir, 'local');
            $aktaPath = $birthCertificate->store($dir, 'local');

            $registration = ChildRegistration::create([
                'parent_id' => $parent->id,
                'package_id' => $data['package_id'],
                'child_name' => $data['child_name'],
                'nickname' => $data['nickname'] ?? null,
                'gender' => $data['gender'],
                'birth_place' => $data['birth_place'] ?? null,
                'birth_date' => $data['birth_date'],
                'allergies' => $data['allergies'] ?? null,
                'special_notes' => $data['special_notes'] ?? null,
                'kk_document_path' => $kkPath,
                'birth_certificate_path' => $aktaPath,
                'status' => 'pending',
            ]);

            $this->notificationService->notifyHeadCaregivers(
                'registration_submitted',
                'Pendaftaran Anak Baru',
                "{$parent->name} mendaftarkan {$registration->child_name} untuk diverifikasi.",
                ChildRegistration::class,
                $registration->id
            );

            return $registration->load(['package', 'parent']);
        });
    }

    public function resubmit(
        ChildRegistration $registration,
        array $data,
        ?UploadedFile $kkDocument = null,
        ?UploadedFile $birthCertificate = null
    ): ChildRegistration {
        if ($registration->status !== 'rejected') {
            throw ValidationException::withMessages([
                'status' => ['Hanya pendaftaran berstatus ditolak yang dapat diperbaiki dan dikirim ulang.'],
            ]);
        }

        if (isset($data['package_id'])) {
            $package = Package::findOrFail($data['package_id']);
            if (! $package->is_active) {
                throw ValidationException::withMessages([
                    'package_id' => ['Paket yang dipilih sedang tidak aktif.'],
                ]);
            }
        }

        return DB::transaction(function () use ($registration, $data, $kkDocument, $birthCertificate) {
            $dir = "private/registrations/{$registration->parent_id}";
            $updates = Arr::only($data, [
                'package_id',
                'child_name',
                'nickname',
                'gender',
                'birth_place',
                'birth_date',
                'allergies',
                'special_notes',
            ]);

            if ($kkDocument) {
                if ($registration->kk_document_path) {
                    Storage::disk('local')->delete($registration->kk_document_path);
                }
                $updates['kk_document_path'] = $kkDocument->store($dir, 'local');
            }

            if ($birthCertificate) {
                if ($registration->birth_certificate_path) {
                    Storage::disk('local')->delete($registration->birth_certificate_path);
                }
                $updates['birth_certificate_path'] = $birthCertificate->store($dir, 'local');
            }

            $updates['status'] = 'pending';
            $updates['rejection_reason'] = null;
            $updates['verified_by'] = null;
            $updates['verified_at'] = null;

            $registration->update($updates);

            $this->notificationService->notifyHeadCaregivers(
                'registration_resubmitted',
                'Perbaikan Pendaftaran Anak',
                "Pendaftaran {$registration->child_name} telah diperbaiki dan dikirim ulang.",
                ChildRegistration::class,
                $registration->id
            );

            return $registration->fresh(['package', 'parent']);
        });
    }

    public function verify(
        ChildRegistration $registration,
        User $verifier,
        string $status,
        ?string $rejectionReason = null
    ): ChildRegistration {
        if ($registration->status !== 'pending') {
            throw ValidationException::withMessages([
                'status' => ['Pendaftaran ini sudah diverifikasi sebelumnya.'],
            ]);
        }

        return DB::transaction(function () use ($registration, $verifier, $status, $rejectionReason) {
            $registration->update([
                'status' => $status,
                'rejection_reason' => $status === 'rejected' ? $rejectionReason : null,
                'verified_by' => $verifier->id,
                'verified_at' => now(),
            ]);

            if ($status === 'approved') {
                Child::create([
                    'parent_id' => $registration->parent_id,
                    'registration_id' => $registration->id,
                    'package_id' => $registration->package_id,
                    'full_name' => $registration->child_name,
                    'nickname' => $registration->nickname,
                    'gender' => $registration->gender,
                    'birth_place' => $registration->birth_place,
                    'birth_date' => $registration->birth_date,
                    'allergies' => $registration->allergies,
                    'special_notes' => $registration->special_notes,
                    'status' => 'active',
                ]);

                $this->notificationService->send(
                    $registration->parent_id,
                    'registration_approved',
                    'Pendaftaran Anak Disetujui',
                    "Pendaftaran {$registration->child_name} telah disetujui. Data anak kini aktif.",
                    ChildRegistration::class,
                    $registration->id
                );
            } else {
                $this->notificationService->send(
                    $registration->parent_id,
                    'registration_rejected',
                    'Pendaftaran Perlu Perbaikan',
                    "Pendaftaran {$registration->child_name} ditolak: {$rejectionReason}",
                    ChildRegistration::class,
                    $registration->id
                );
            }

            return $registration->fresh(['package', 'parent', 'verifier', 'child']);
        });
    }
}
