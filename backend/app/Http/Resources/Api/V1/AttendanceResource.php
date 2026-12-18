<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AttendanceResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'attendance_date' => $this->attendance_date?->toDateString(),
            'check_in_at' => $this->check_in_at?->toIso8601String(),
            'check_out_at' => $this->check_out_at?->toIso8601String(),
            'is_late_pickup' => $this->is_late_pickup,
            'late_minutes' => $this->late_minutes,
            'picked_up_by' => $this->picked_up_by,
            'notes' => $this->notes,
            'child' => new ChildResource($this->whenLoaded('child')),
            'recorder' => new UserResource($this->whenLoaded('recorder')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
