<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Package\StorePackageRequest;
use App\Http\Requests\Api\V1\Package\UpdatePackageRequest;
use App\Http\Resources\Api\V1\PackageResource;
use App\Models\Package;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class PackageController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $query = Package::query()->orderBy('duration_type')->orderBy('price');

        if ($request->filled('is_active')) {
            $query->where('is_active', filter_var($request->input('is_active'), FILTER_VALIDATE_BOOLEAN));
        }

        if ($request->filled('duration_type')) {
            $query->where('duration_type', $request->input('duration_type'));
        }

        $packages = $query->get();

        return $this->successResponse(
            PackageResource::collection($packages),
            'Daftar paket berhasil diambil.'
        );
    }

    public function store(StorePackageRequest $request): JsonResponse
    {
        $package = Package::create($request->validated());

        return $this->successResponse(
            new PackageResource($package),
            'Paket berhasil ditambahkan.',
            201
        );
    }

    public function update(UpdatePackageRequest $request, Package $package): JsonResponse
    {
        $package->update($request->validated());

        return $this->successResponse(
            new PackageResource($package->fresh()),
            'Paket berhasil diperbarui.'
        );
    }

    public function destroy(Package $package): JsonResponse
    {
        $isInUse = $package->registrations()->exists()
            || $package->children()->exists()
            || $package->invoices()->exists();

        if ($isInUse) {
            return $this->errorResponse(
                'Paket sedang digunakan pada data pendaftaran, anak, atau tagihan. Nonaktifkan paket (is_active = false) sebagai gantinya.',
                422
            );
        }

        $package->delete();

        return $this->successResponse(null, 'Paket berhasil dihapus.');
    }
}
