<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Child\UpdateChildRequest;
use App\Http\Resources\Api\V1\ChildResource;
use App\Models\Child;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\Gate;

class ChildController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Child::with(['package', 'parent'])->orderBy('full_name');

        if ($user->isParent()) {
            $query->where('parent_id', $user->id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }

        if ($request->filled('package_id')) {
            $query->where('package_id', $request->integer('package_id'));
        }

        if ($request->filled('q')) {
            $term = $request->input('q');
            $query->where(function ($q) use ($term) {
                $q->where('full_name', 'like', "%{$term}%")
                    ->orWhere('nickname', 'like', "%{$term}%");
            });
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            ChildResource::collection($paginator->items()),
            'Daftar data anak berhasil diambil.'
        );
    }

    public function show(Child $child): JsonResponse
    {
        Gate::authorize('view', $child);

        $child->load(['package', 'parent.parentProfile']);

        return $this->successResponse(
            new ChildResource($child),
            'Detail data anak berhasil diambil.'
        );
    }

    public function update(UpdateChildRequest $request, Child $child): JsonResponse
    {
        Gate::authorize('update', $child);

        $data = $request->validated();
        if ($request->user()->isParent()) {
            $data = Arr::except($data, ['package_id', 'status']);
        }

        $child->update($data);

        return $this->successResponse(
            new ChildResource($child->fresh(['package', 'parent'])),
            'Data anak berhasil diperbarui.'
        );
    }
}
