<?php

namespace App\Services;

use App\Models\Notification;
use App\Models\User;

class NotificationService
{
    public function send(
        int $userId,
        string $type,
        string $title,
        string $message,
        ?string $referenceType = null,
        ?int $referenceId = null
    ): Notification {
        return Notification::create([
            'user_id' => $userId,
            'type' => $type,
            'title' => $title,
            'message' => $message,
            'reference_type' => $referenceType,
            'reference_id' => $referenceId,
        ]);
    }

    public function notifyHeadCaregivers(
        string $type,
        string $title,
        string $message,
        ?string $referenceType = null,
        ?int $referenceId = null
    ): void {
        User::where('role', 'head_caregiver')
            ->where('is_active', true)
            ->pluck('id')
            ->each(function (int $caregiverId) use ($type, $title, $message, $referenceType, $referenceId) {
                $this->send($caregiverId, $type, $title, $message, $referenceType, $referenceId);
            });
    }
}
