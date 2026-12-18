<?php

namespace App\Services;

use App\Models\Attendance;
use App\Models\Child;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class AttendanceService
{
    private const PICKUP_CUTOFF_TIME = '17:00:00';

    public function __construct(private readonly NotificationService $notificationService) {}

    public function checkIn(User $recorder, array $data): Attendance
    {
        $child = Child::findOrFail($data['child_id']);

        if ($child->status !== 'active') {
            throw ValidationException::withMessages([
                'child_id' => ['Hanya anak berstatus aktif yang dapat dicatat kehadirannya.'],
            ]);
        }

        $checkInAt = isset($data['check_in_at'])
            ? Carbon::parse($data['check_in_at'])
            : now();

        $attendanceDate = $checkInAt->toDateString();

        $exists = Attendance::where('child_id', $child->id)
            ->whereDate('attendance_date', $attendanceDate)
            ->exists();

        if ($exists) {
            throw ValidationException::withMessages([
                'child_id' => ['Jam masuk anak untuk tanggal ini sudah tercatat.'],
            ]);
        }

        return DB::transaction(function () use ($child, $recorder, $attendanceDate, $checkInAt, $data) {
            $attendance = Attendance::create([
                'child_id' => $child->id,
                'attendance_date' => $attendanceDate,
                'check_in_at' => $checkInAt,
                'notes' => $data['notes'] ?? null,
                'recorded_by' => $recorder->id,
            ]);

            $timeLabel = $checkInAt->format('H:i');
            $this->notificationService->send(
                $child->parent_id,
                'attendance_checked_in',
                'Anak Telah Dititipkan',
                "{$child->full_name} telah tiba di daycare pada pukul {$timeLabel}.",
                Attendance::class,
                $attendance->id
            );

            return $attendance->load(['child', 'recorder']);
        });
    }

    public function checkOut(Attendance $attendance, array $data): Attendance
    {
        if ($attendance->check_out_at !== null) {
            throw ValidationException::withMessages([
                'attendance' => ['Jam jemput untuk kehadiran ini sudah tercatat.'],
            ]);
        }

        $checkOutAt = isset($data['check_out_at'])
            ? Carbon::parse($data['check_out_at'])
            : now();

        if ($checkOutAt->lt($attendance->check_in_at)) {
            throw ValidationException::withMessages([
                'check_out_at' => ['Jam jemput tidak boleh lebih awal dari jam masuk.'],
            ]);
        }

        $cutoff = Carbon::parse($attendance->attendance_date->toDateString().' '.self::PICKUP_CUTOFF_TIME);
        $isLate = $checkOutAt->gt($cutoff);
        $lateMinutes = $isLate ? (int) $cutoff->diffInMinutes($checkOutAt) : 0;

        return DB::transaction(function () use ($attendance, $checkOutAt, $isLate, $lateMinutes, $data) {
            $attendance->update([
                'check_out_at' => $checkOutAt,
                'is_late_pickup' => $isLate,
                'late_minutes' => $lateMinutes,
                'picked_up_by' => $data['picked_up_by'] ?? null,
                'notes' => $data['notes'] ?? $attendance->notes,
            ]);

            $child = $attendance->child;
            $timeLabel = $checkOutAt->format('H:i');

            if ($isLate) {
                $this->notificationService->send(
                    $child->parent_id,
                    'attendance_late_pickup',
                    'Catatan Keterlambatan Penjemputan',
                    "{$child->full_name} dijemput pukul {$timeLabel} (terlambat {$lateMinutes} menit melewati batas pukul 17:00).",
                    Attendance::class,
                    $attendance->id
                );
            } else {
                $this->notificationService->send(
                    $child->parent_id,
                    'attendance_checked_out',
                    'Anak Telah Dijemput',
                    "{$child->full_name} telah dijemput pada pukul {$timeLabel}.",
                    Attendance::class,
                    $attendance->id
                );
            }

            return $attendance->fresh(['child', 'recorder']);
        });
    }
}
