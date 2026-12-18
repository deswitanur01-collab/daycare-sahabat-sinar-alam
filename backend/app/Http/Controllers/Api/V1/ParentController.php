<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\Api\V1\ChildResource;
use App\Http\Resources\Api\V1\UserResource;
use App\Models\User;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ParentController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $query = User::with(['parentProfile'])
            ->withCount('children')
            ->where('role', 'parent')
            ->orderBy('name');

        if ($request->filled('q')) {
            $term = $request->input('q');
            $query->where(function ($q) use ($term) {
                $q->where('name', 'like', "%{$term}%")
                    ->orWhere('email', 'like', "%{$term}%")
                    ->orWhere('phone', 'like', "%{$term}%");
            });
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        $items = collect($paginator->items())->map(function (User $parent) {
            return array_merge(
                (new UserResource($parent))->resolve(),
                ['children_count' => $parent->children_count]
            );
        });

        return $this->paginatedResponse(
            $paginator,
            $items,
            'Daftar data orang tua berhasil diambil.'
        );
    }

    public function show(User $parent): JsonResponse
    {
        if (! $parent->isParent()) {
            return $this->errorResponse('Data orang tua tidak ditemukan.', 404);
        }

        $parent->load(['parentProfile', 'children.package']);

        return $this->successResponse([
            'parent' => new UserResource($parent),
            'children' => ChildResource::collection($parent->children),
        ], 'Detail data orang tua berhasil diambil.');
    }
}
