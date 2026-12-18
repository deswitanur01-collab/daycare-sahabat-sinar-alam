<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Activity\StoreActivityRequest;
use App\Http\Requests\Api\V1\Activity\UpdateActivityRequest;
use App\Http\Resources\Api\V1\DailyActivityResource;
use App\Models\Child;
use App\Models\DailyActivity;
use App\Services\NotificationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class DailyActivityController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly NotificationService $notificationService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = DailyActivity::with(['child', 'creator', 'mediaFiles'])
            ->orderByDesc('activity_date')
            ->orderByDesc('activity_time');

        if ($user->isParent()) {
            $query->where(function ($q) use ($user) {
                $q->where('is_shared', true)
                    ->orWhereHas('child', fn ($cq) => $cq->where('parent_id', $user->id));
            });
        }

        if ($request->filled('child_id')) {
            $childId = $request->integer('child_id');
            $query->where(function ($q) use ($childId) {
                $q->where('child_id', $childId)->orWhere('is_shared', true);
            });
        }

        if ($request->filled('date')) {
            $query->whereDate('activity_date', $request->input('date'));
        }

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereDate('activity_date', '>=', $request->input('start_date'))
                ->whereDate('activity_date', '<=', $request->input('end_date'));
        }

        if ($request->filled('category')) {
            $query->where('category', $request->input('category'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            DailyActivityResource::collection($paginator->items()),
            'Daftar aktivitas harian berhasil diambil.'
        );
    }

    public function store(StoreActivityRequest $request): JsonResponse
    {
        $data = $request->validated();
        $isShared = (bool) ($data['is_shared'] ?? false);

        $activity = DailyActivity::create([
            'child_id' => $isShared ? ($data['child_id'] ?? null) : $data['child_id'],
            'activity_date' => $data['activity_date'],
            'activity_time' => $data['activity_time'],
            'category' => $data['category'],
            'title' => $data['title'],
            'description' => $data['description'] ?? null,
            'is_shared' => $isShared,
            'created_by' => $request->user()->id,
        ]);

        if ($activity->child_id) {
            $child = Child::find($activity->child_id);
            if ($child) {
                $this->notificationService->send(
                    $child->parent_id,
                    'activity_recorded',
                    'Aktivitas Harian Baru',
                    "Aktivitas '{$activity->title}' untuk {$child->full_name} telah dicatat.",
                    DailyActivity::class,
                    $activity->id
                );
            }
        }

        return $this->successResponse(
            new DailyActivityResource($activity->load(['child', 'creator'])),
            'Aktivitas harian berhasil dicatat.',
            201
        );
    }

    public function update(UpdateActivityRequest $request, DailyActivity $activity): JsonResponse
    {
        $activity->update($request->validated());

        return $this->successResponse(
            new DailyActivityResource($activity->fresh(['child', 'creator', 'mediaFiles'])),
            'Aktivitas harian berhasil diperbarui.'
        );
    }

    public function destroy(DailyActivity $activity): JsonResponse
    {
        $activity->delete();

        return $this->successResponse(null, 'Aktivitas harian berhasil dihapus.');
    }
}
