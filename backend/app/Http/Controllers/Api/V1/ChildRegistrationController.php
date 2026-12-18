<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Registration\StoreRegistrationRequest;
use App\Http\Requests\Api\V1\Registration\UpdateRegistrationRequest;
use App\Http\Requests\Api\V1\Registration\VerifyRegistrationRequest;
use App\Http\Resources\Api\V1\ChildRegistrationResource;
use App\Models\ChildRegistration;
use App\Services\RegistrationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class ChildRegistrationController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly RegistrationService $registrationService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = ChildRegistration::with(['package', 'parent', 'child'])
            ->latest();

        if ($user->isParent()) {
            $query->where('parent_id', $user->id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            ChildRegistrationResource::collection($paginator->items()),
            'Daftar pendaftaran anak berhasil diambil.'
        );
    }

    public function store(StoreRegistrationRequest $request): JsonResponse
    {
        $registration = $this->registrationService->submit(
            $request->user(),
            $request->validated(),
            $request->file('kk_document'),
            $request->file('birth_certificate')
        );

        return $this->successResponse(
            new ChildRegistrationResource($registration),
            'Pendaftaran anak berhasil dikirim dan menunggu verifikasi.',
            201
        );
    }

    public function show(ChildRegistration $registration): JsonResponse
    {
        Gate::authorize('view', $registration);

        $registration->load(['package', 'parent.parentProfile', 'verifier', 'child']);

        return $this->successResponse(
            new ChildRegistrationResource($registration),
            'Detail pendaftaran anak berhasil diambil.'
        );
    }

    public function update(UpdateRegistrationRequest $request, ChildRegistration $registration): JsonResponse
    {
        Gate::authorize('update', $registration);

        $updated = $this->registrationService->resubmit(
            $registration,
            $request->validated(),
            $request->file('kk_document'),
            $request->file('birth_certificate')
        );

        return $this->successResponse(
            new ChildRegistrationResource($updated),
            'Data pendaftaran berhasil diperbarui dan dikirim ulang.'
        );
    }

    public function verify(VerifyRegistrationRequest $request, ChildRegistration $registration): JsonResponse
    {
        Gate::authorize('verify', $registration);

        $verified = $this->registrationService->verify(
            $registration,
            $request->user(),
            $request->validated('status'),
            $request->validated('rejection_reason')
        );

        $message = $verified->status === 'approved'
            ? 'Pendaftaran anak disetujui.'
            : 'Pendaftaran anak ditolak dengan catatan perbaikan.';

        return $this->successResponse(
            new ChildRegistrationResource($verified),
            $message
        );
    }

    public function downloadDocument(ChildRegistration $registration, string $type): StreamedResponse|JsonResponse
    {
        Gate::authorize('view', $registration);

        $path = match ($type) {
            'kk' => $registration->kk_document_path,
            'birth_certificate' => $registration->birth_certificate_path,
            default => null,
        };

        if (! $path || ! Storage::disk('local')->exists($path)) {
            return $this->errorResponse('Dokumen tidak ditemukan.', 404);
        }

        return Storage::disk('local')->response($path);
    }
}
