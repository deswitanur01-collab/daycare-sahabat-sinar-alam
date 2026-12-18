<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Notification\BroadcastNotificationRequest;
use App\Http\Resources\Api\V1\NotificationResource;
use App\Models\Notification;
use App\Models\User;
use App\Services\NotificationService;
use App\Traits\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NotificationController extends Controller
{
    use ApiResponse;

    public function __construct(private readonly NotificationService $notificationService) {}

    public function index(Request $request): JsonResponse
    {
        $user = $request->user();
        $paginator = Notification::where('user_id', $user->id)
            ->latest()
            ->paginate($request->integer('per_page', 15));

        $unreadCount = Notification::where('user_id', $user->id)
            ->whereNull('read_at')
            ->count();

        return response()->json([
            'success' => true,
            'message' => 'Daftar notifikasi berhasil diambil.',
            'data' => NotificationResource::collection($paginator->items()),
            'unread_count' => $unreadCount,
            'meta' => [
                'current_page' => $paginator->currentPage(),
                'last_page' => $paginator->lastPage(),
                'per_page' => $paginator->perPage(),
                'total' => $paginator->total(),
            ],
        ]);
    }

    public function markAsRead(Notification $notification): JsonResponse
    {
        Gate::authorize('update', $notification);

        if ($notification->read_at === null) {
            $notification->update(['read_at' => now()]);
        }

        return $this->successResponse(
            new NotificationResource($notification->fresh()),
            'Notifikasi ditandai telah dibaca.'
        );
    }

    public function markAllAsRead(Request $request): JsonResponse
    {
        Notification::where('user_id', $request->user()->id)
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        return $this->successResponse(null, 'Semua notifikasi ditandai telah dibaca.');
    }

    public function broadcast(BroadcastNotificationRequest $request): JsonResponse
    {
        $data = $request->validated();
        $targetIds = ! empty($data['user_ids'])
            ? $data['user_ids']
            : User::where('role', 'parent')->where('is_active', true)->pluck('id')->all();

        foreach ($targetIds as $userId) {
            $this->notificationService->send(
                (int) $userId,
                'announcement',
                $data['title'],
                $data['message']
            );
        }

        return $this->successResponse(
            ['sent_count' => count($targetIds)],
            'Pengumuman berhasil dikirim.',
            201
        );
    }
}
