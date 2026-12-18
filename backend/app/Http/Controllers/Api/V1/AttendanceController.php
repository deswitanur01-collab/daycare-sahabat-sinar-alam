<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Attendance\CheckInRequest;
use App\Http\Requests\Api\V1\Attendance\CheckOutRequest;
use App\Http\Resources\Api\V1\AttendanceResource;
use App\Models\Attendance;
use App\Services\AttendanceService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class AttendanceController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly AttendanceService $attendanceService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Attendance::with(['child', 'recorder'])
            ->orderByDesc('attendance_date')
            ->orderByDesc('check_in_at');

        if ($user->isParent()) {
            $query->whereHas('child', fn ($q) => $q->where('parent_id', $user->id));
        }

        if ($request->filled('child_id')) {
            $query->where('child_id', $request->integer('child_id'));
        }

        if ($request->filled('date')) {
            $query->whereDate('attendance_date', $request->input('date'));
        }

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereDate('attendance_date', '>=', $request->input('start_date'))
                ->whereDate('attendance_date', '<=', $request->input('end_date'));
        }

        if ($request->filled('is_late_pickup')) {
            $query->where('is_late_pickup', filter_var($request->input('is_late_pickup'), FILTER_VALIDATE_BOOLEAN));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            AttendanceResource::collection($paginator->items()),
            'Daftar kehadiran anak berhasil diambil.'
        );
    }

    public function checkIn(CheckInRequest $request): JsonResponse
    {
        $attendance = $this->attendanceService->checkIn($request->user(), $request->validated());

        return $this->successResponse(
            new AttendanceResource($attendance),
            'Jam masuk anak berhasil dicatat.',
            201
        );
    }

    public function checkOut(CheckOutRequest $request, Attendance $attendance): JsonResponse
    {
        $updated = $this->attendanceService->checkOut($attendance, $request->validated());

        $message = $updated->is_late_pickup
            ? "Jam jemput dicatat dengan keterlambatan {$updated->late_minutes} menit."
            : 'Jam jemput anak berhasil dicatat tepat waktu.';

        return $this->successResponse(
            new AttendanceResource($updated),
            $message
        );
    }
}
