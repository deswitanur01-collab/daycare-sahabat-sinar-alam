<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class MediaFileResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'activity_id' => $this->activity_id,
            'media_type' => $this->media_type,
            'mime_type' => $this->mime_type,
            'file_size' => $this->file_size,
            'caption' => $this->caption,
            'captured_date' => $this->captured_date?->toDateString(),
            'stream_url' => url("/api/v1/media/{$this->id}/stream"),
            'child' => new ChildResource($this->whenLoaded('child')),
            'activity' => new DailyActivityResource($this->whenLoaded('activity')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
