<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DailyActivityResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'activity_date' => $this->activity_date?->toDateString(),
            'activity_time' => $this->activity_time,
            'category' => $this->category,
            'title' => $this->title,
            'description' => $this->description,
            'is_shared' => $this->is_shared,
            'child' => new ChildResource($this->whenLoaded('child')),
            'creator' => new UserResource($this->whenLoaded('creator')),
            'media_files' => MediaFileResource::collection($this->whenLoaded('mediaFiles')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
