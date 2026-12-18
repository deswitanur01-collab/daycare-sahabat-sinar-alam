<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\AttendanceResource;
use App\Http\Resources\Api\V1\ChildConditionResource;
use App\Http\Resources\Api\V1\ChildResource;
use App\Http\Resources\Api\V1\DailyActivityResource;
use App\Http\Resources\Api\V1\MediaFileResource;
use App\Models\Attendance;
use App\Models\Child;
use App\Models\ChildCondition;
use App\Models\DailyActivity;
use App\Models\MediaFile;
use App\Traits\ApiResponse;
use Carbon\Carbon;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class HistoryController extends Controller
{
    use ApiResponse;

    public function show(Request $request, Child $child): JsonResponse
    {
        Gate::authorize('view', $child);

        [$startDate, $endDate] = $this->resolveDateRange($request);
        $type = $request->input('type', 'all');

        $payload = [
            'child' => new ChildResource($child->load('package')),
            'period' => [
                'start_date' => $startDate,
                'end_date' => $endDate,
            ],
        ];

        if ($type === 'all' || $type === 'attendances') {
            $attendances = Attendance::where('child_id', $child->id)
                ->whereDate('attendance_date', '>=', $startDate)
                ->whereDate('attendance_date', '<=', $endDate)
                ->orderByDesc('attendance_date')
                ->get();
            $payload['attendances'] = AttendanceResource::collection($attendances);
        }

        if ($type === 'all' || $type === 'activities') {
            $activities = DailyActivity::with('mediaFiles')
                ->where(function ($q) use ($child) {
                    $q->where('child_id', $child->id)->orWhere('is_shared', true);
                })
                ->whereDate('activity_date', '>=', $startDate)
                ->whereDate('activity_date', '<=', $endDate)
                ->orderByDesc('activity_date')
                ->orderByDesc('activity_time')
                ->get();
            $payload['activities'] = DailyActivityResource::collection($activities);
        }

        if ($type === 'all' || $type === 'conditions') {
            $conditions = ChildCondition::where('child_id', $child->id)
                ->whereDate('recorded_date', '>=', $startDate)
                ->whereDate('recorded_date', '<=', $endDate)
                ->orderByDesc('recorded_date')
                ->get();
            $payload['conditions'] = ChildConditionResource::collection($conditions);
        }

        if ($type === 'all' || $type === 'media') {
            $media = MediaFile::where(function ($q) use ($child) {
                $q->where('child_id', $child->id)
                    ->orWhere(function ($sq) {
                        $sq->whereNull('child_id')
                            ->where(function ($aq) {
                                $aq->whereNull('activity_id')
                                    ->orWhereHas('activity', fn ($act) => $act->where('is_shared', true));
                            });
                    });
            })
                ->whereDate('captured_date', '>=', $startDate)
                ->whereDate('captured_date', '<=', $endDate)
                ->orderByDesc('captured_date')
                ->get();
            $payload['media'] = MediaFileResource::collection($media);
        }

        return $this->successResponse($payload, 'Riwayat pemantauan anak berhasil diambil.');
    }

    /**
     * @return array{0: string, 1: string}
     */
    private function resolveDateRange(Request $request): array
    {
        if ($request->filled('start_date') && $request->filled('end_date')) {
            return [
                Carbon::parse($request->input('start_date'))->toDateString(),
                Carbon::parse($request->input('end_date'))->toDateString(),
            ];
        }

        $today = now();
        $period = $request->input('period', 'monthly');

        return match ($period) {
            'daily' => [$today->toDateString(), $today->toDateString()],
            'weekly' => [$today->copy()->startOfWeek()->toDateString(), $today->copy()->endOfWeek()->toDateString()],
            default => [$today->copy()->startOfMonth()->toDateString(), $today->copy()->endOfMonth()->toDateString()],
        };
    }
}
