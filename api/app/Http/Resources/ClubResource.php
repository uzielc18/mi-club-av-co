<?php

namespace App\Http\Resources;

use App\Models\Club;

class ClubResource extends Resource
{
    public function __construct(private readonly Club $club)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->club->id,
            'nombre' => $this->club->nombre,
            'tipo' => $this->club->tipo,
            'slug' => $this->club->slug,
            'activo' => $this->club->activo,
            'createdAt' => $this->club->created_at?->toISOString(),
            'updatedAt' => $this->club->updated_at?->toISOString(),
        ];
    }
}
