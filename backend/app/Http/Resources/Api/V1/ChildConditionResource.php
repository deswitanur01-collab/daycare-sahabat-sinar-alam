<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ChildConditionResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'recorded_date' => $this->recorded_date?->toDateString(),
            'breakfast' => $this->breakfast,
            'bowel_movement' => $this->bowel_movement,
            'milk_intake' => $this->milk_intake,
            'health_status' => $this->health_status,
            'private_notes' => $this->private_notes,
            'child' => new ChildResource($this->whenLoaded('child')),
            'recorder' => new UserResource($this->whenLoaded('recorder')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
