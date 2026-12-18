<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class DevelopmentReportResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'child_id' => $this->child_id,
            'semester' => $this->semester,
            'academic_year' => $this->academic_year,
            'age_in_months' => $this->age_in_months,
            'fine_motor_notes' => $this->fine_motor_notes,
            'gross_motor_notes' => $this->gross_motor_notes,
            'language_speech_notes' => $this->language_speech_notes,
            'social_independence_notes' => $this->social_independence_notes,
            'conclusion' => $this->conclusion,
            'recommendation' => $this->recommendation,
            'status' => $this->status,
            'published_at' => $this->published_at?->toIso8601String(),
            'child' => new ChildResource($this->whenLoaded('child')),
            'creator' => new UserResource($this->whenLoaded('creator')),
            'created_at' => $this->created_at?->toIso8601String(),
        ];
    }
}
