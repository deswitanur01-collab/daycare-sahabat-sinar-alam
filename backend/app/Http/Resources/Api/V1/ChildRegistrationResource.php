<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ChildRegistrationResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'parent_id' => $this->parent_id,
            'package_id' => $this->package_id,
            'child_name' => $this->child_name,
            'nickname' => $this->nickname,
            'gender' => $this->gender,
            'birth_place' => $this->birth_place,
            'birth_date' => $this->birth_date?->toDateString(),
            'allergies' => $this->allergies,
            'special_notes' => $this->special_notes,
            'status' => $this->status,
            'rejection_reason' => $this->rejection_reason,
            'verified_at' => $this->verified_at?->toIso8601String(),
            'kk_document_url' => url("/api/v1/registrations/{$this->id}/documents/kk"),
            'birth_certificate_url' => url("/api/v1/registrations/{$this->id}/documents/birth_certificate"),
            'package' => new PackageResource($this->whenLoaded('package')),
            'parent' => new UserResource($this->whenLoaded('parent')),
            'verifier' => new UserResource($this->whenLoaded('verifier')),
            'child_id' => $this->whenLoaded('child', fn () => $this->child?->id),
            'created_at' => $this->created_at?->toIso8601String(),
            'updated_at' => $this->updated_at?->toIso8601String(),
        ];
    }
}
