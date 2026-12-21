<?php

namespace App\Http\Resources;

use App\Models\Clase;

class ClaseResource extends Resource
{
    public function __construct(private readonly Clase $clase)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->clase->id,
            'clubId' => $this->clase->club_id,
            'nombre' => $this->clase->nombre,
            'edadMin' => $this->clase->edad_min,
            'edadMax' => $this->clase->edad_max,
            'instructorId' => $this->clase->instructor_id,
            'instructor' => $this->clase->relationLoaded('instructor') && $this->clase->instructor
                ? (new UserResource($this->clase->instructor))->toArray()
                : null,
            'activo' => $this->clase->activo,
            'createdAt' => $this->clase->created_at?->toISOString(),
            'updatedAt' => $this->clase->updated_at?->toISOString(),
        ];
    }
}
