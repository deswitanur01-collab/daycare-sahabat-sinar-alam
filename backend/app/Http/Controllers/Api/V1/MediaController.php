<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Media\StoreMediaRequest;
use App\Http\Resources\Api\V1\MediaFileResource;
use App\Models\MediaFile;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;

class MediaController extends Controller
{
    use ApiResponse;

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = MediaFile::with(['child', 'activity'])
            ->orderByDesc('captured_date')
            ->orderByDesc('id');

        if ($user->isParent()) {
            $query->where(function ($q) use ($user) {
                $q->whereHas('child', fn ($cq) => $cq->where('parent_id', $user->id))
                    ->orWhere(function ($sq) {
                        $sq->whereNull('child_id')
                            ->where(function ($aq) {
                                $aq->whereNull('activity_id')
                                    ->orWhereHas('activity', fn ($act) => $act->where('is_shared', true));
                            });
                    });
            });
        }

        if ($request->filled('child_id')) {
            $childId = $request->integer('child_id');
            $query->where(function ($q) use ($childId) {
                $q->where('child_id', $childId)->orWhereNull('child_id');
            });
        }

        if ($request->filled('date')) {
            $query->whereDate('captured_date', $request->input('date'));
        }

        if ($request->filled('media_type')) {
            $query->where('media_type', $request->input('media_type'));
        }

        $paginator = $query->paginate($request->integer('per_page', 15));

        return $this->paginatedResponse(
            $paginator,
            MediaFileResource::collection($paginator->items()),
            'Daftar media kegiatan berhasil diambil.'
        );
    }

    public function store(StoreMediaRequest $request): JsonResponse
    {
        $file = $request->file('file');
        $mimeType = $file->getMimeType() ?? 'application/octet-stream';
        $mediaType = str_starts_with($mimeType, 'video/') ? 'video' : 'image';
        $capturedDate = $request->input('captured_date', now()->toDateString());

        $path = $file->store('private/media/'.date('Y/m'), 'local');

        $media = MediaFile::create([
            'child_id' => $request->input('child_id'),
            'activity_id' => $request->input('activity_id'),
            'media_type' => $mediaType,
            'file_path' => $path,
            'mime_type' => $mimeType,
            'file_size' => $file->getSize() ?: 0,
            'caption' => $request->input('caption'),
            'captured_date' => $capturedDate,
            'uploaded_by' => $request->user()->id,
        ]);

        return $this->successResponse(
            new MediaFileResource($media->load(['child', 'activity'])),
            'Media kegiatan berhasil diunggah.',
            201
        );
    }

    public function stream(Request $request, MediaFile $media): StreamedResponse|JsonResponse
    {
        $user = $request->user();

        $allowed = $user->isHeadCaregiver()
            || ($media->child_id !== null && $media->child?->parent_id === $user->id)
            || ($media->child_id === null && ($media->activity_id === null || $media->activity?->is_shared));

        if (! $allowed) {
            return $this->errorResponse('Anda tidak memiliki hak akses untuk media ini.', 403);
        }

        if (! Storage::disk('local')->exists($media->file_path)) {
            return $this->errorResponse('File media tidak ditemukan.', 404);
        }

        return Storage::disk('local')->response($media->file_path);
    }

    public function destroy(MediaFile $media): JsonResponse
    {
        if ($media->file_path) {
            Storage::disk('local')->delete($media->file_path);
        }

        $media->delete();

        return $this->successResponse(null, 'Media kegiatan berhasil dihapus.');
    }
}
