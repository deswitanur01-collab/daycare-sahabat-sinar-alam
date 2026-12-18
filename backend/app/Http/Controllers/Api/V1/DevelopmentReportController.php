<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Report\StoreReportRequest;
use App\Http\Requests\Api\V1\Report\UpdateReportRequest;
use App\Http\Resources\Api\V1\DevelopmentReportResource;
use App\Models\Child;
use App\Models\DevelopmentReport;
use App\Services\NotificationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class DevelopmentReportController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly NotificationService $notificationService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = DevelopmentReport::with(['child', 'creator'])
            ->orderByDesc('academic_year')
            ->orderByDesc('id');

        if ($user->isParent()) {
            $query->where('status', 'published')
                ->whereHas('child', fn ($q) => $q->where('parent_id', $user->id));
        } elseif ($request->filled('status')) {
            $query->where('status', $request->input('status'));
        }

        if ($request->filled('child_id')) {
            $query->where('child_id', $request->integer('child_id'));
        }

        if ($request->filled('semester')) {
            $query->where('semester', $request->input('semester'));
        }

        if ($request->filled('academic_year')) {
            $query->where('academic_year', $request->input('academic_year'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            DevelopmentReportResource::collection($paginator->items()),
            'Daftar laporan perkembangan semester berhasil diambil.'
        );
    }

    public function store(StoreReportRequest $request): JsonResponse
    {
        $data = $request->validated();

        $exists = DevelopmentReport::where('child_id', $data['child_id'])
            ->where('semester', $data['semester'])
            ->where('academic_year', $data['academic_year'])
            ->exists();

        if ($exists) {
            return $this->errorResponse(
                'Laporan perkembangan untuk anak, semester, dan tahun ajaran ini sudah ada.',
                422
            );
        }

        $child = Child::findOrFail($data['child_id']);
        $ageInMonths = $data['age_in_months']
            ?? ($child->birth_date ? (int) $child->birth_date->diffInMonths(now()) : null);

        $report = DevelopmentReport::create([
            'child_id' => $child->id,
            'semester' => $data['semester'],
            'academic_year' => $data['academic_year'],
            'age_in_months' => $ageInMonths,
            'fine_motor_notes' => $data['fine_motor_notes'] ?? null,
            'gross_motor_notes' => $data['gross_motor_notes'] ?? null,
            'language_speech_notes' => $data['language_speech_notes'] ?? null,
            'social_independence_notes' => $data['social_independence_notes'] ?? null,
            'conclusion' => $data['conclusion'] ?? null,
            'recommendation' => $data['recommendation'] ?? null,
            'status' => 'draft',
            'created_by' => $request->user()->id,
        ]);

        return $this->successResponse(
            new DevelopmentReportResource($report->load(['child', 'creator'])),
            'Draft laporan perkembangan semester berhasil dibuat.',
            201
        );
    }

    public function show(DevelopmentReport $report): JsonResponse
    {
        Gate::authorize('view', $report);

        $report->load(['child', 'creator']);

        return $this->successResponse(
            new DevelopmentReportResource($report),
            'Detail laporan perkembangan semester berhasil diambil.'
        );
    }

    public function update(UpdateReportRequest $request, DevelopmentReport $report): JsonResponse
    {
        $report->update($request->validated());

        return $this->successResponse(
            new DevelopmentReportResource($report->fresh(['child', 'creator'])),
            'Laporan perkembangan semester berhasil diperbarui.'
        );
    }

    public function publish(DevelopmentReport $report): JsonResponse
    {
        if ($report->status === 'published') {
            return $this->errorResponse('Laporan ini sudah diterbitkan sebelumnya.', 422);
        }

        $report->update([
            'status' => 'published',
            'published_at' => now(),
        ]);

        $child = $report->child;
        if ($child) {
            $this->notificationService->send(
                $child->parent_id,
                'report_published',
                'Laporan Perkembangan Semester Terbit',
                "Laporan perkembangan semester {$report->semester} ({$report->academic_year}) untuk {$child->full_name} telah tersedia.",
                DevelopmentReport::class,
                $report->id
            );
        }

        return $this->successResponse(
            new DevelopmentReportResource($report->fresh(['child', 'creator'])),
            'Laporan perkembangan semester berhasil diterbitkan.'
        );
    }
}
