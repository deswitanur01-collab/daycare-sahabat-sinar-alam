<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Condition\StoreConditionRequest;
use App\Http\Requests\Api\V1\Condition\UpdateConditionRequest;
use App\Http\Resources\Api\V1\ChildConditionResource;
use App\Models\Child;
use App\Models\ChildCondition;
use App\Services\NotificationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ChildConditionController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly NotificationService $notificationService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = ChildCondition::with(['child', 'recorder'])
            ->orderByDesc('recorded_date')
            ->orderByDesc('id');

        if ($user->isParent()) {
            $query->whereHas('child', fn ($q) => $q->where('parent_id', $user->id));
        }

        if ($request->filled('child_id')) {
            $query->where('child_id', $request->integer('child_id'));
        }

        if ($request->filled('date')) {
            $query->whereDate('recorded_date', $request->input('date'));
        }

        if ($request->filled('start_date') && $request->filled('end_date')) {
            $query->whereDate('recorded_date', '>=', $request->input('start_date'))
                ->whereDate('recorded_date', '<=', $request->input('end_date'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            ChildConditionResource::collection($paginator->items()),
            'Daftar kondisi anak berhasil diambil.'
        );
    }

    public function store(StoreConditionRequest $request): JsonResponse
    {
        $data = $request->validated();
        $data['recorded_by'] = $request->user()->id;

        $condition = ChildCondition::create($data);
        $child = Child::find($condition->child_id);

        if ($child) {
            $this->notificationService->send(
                $child->parent_id,
                'condition_recorded',
                'Catatan Kondisi Anak',
                "Catatan kondisi {$child->full_name} ({$condition->health_status}) telah ditambahkan.",
                ChildCondition::class,
                $condition->id
            );
        }

        return $this->successResponse(
            new ChildConditionResource($condition->load(['child', 'recorder'])),
            'Kondisi anak berhasil dicatat.',
            201
        );
    }

    public function update(UpdateConditionRequest $request, ChildCondition $condition): JsonResponse
    {
        $condition->update($request->validated());

        return $this->successResponse(
            new ChildConditionResource($condition->fresh(['child', 'recorder'])),
            'Catatan kondisi anak berhasil diperbarui.'
        );
    }

    public function destroy(ChildCondition $condition): JsonResponse
    {
        $condition->delete();

        return $this->successResponse(null, 'Catatan kondisi anak berhasil dihapus.');
    }
}
