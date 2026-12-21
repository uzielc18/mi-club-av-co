<?php

namespace App\Http\Resources;

use App\Models\Unidad;

class UnidadResource extends Resource
{
    public function __construct(private readonly Unidad $unidad)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->unidad->id,
            'claseId' => $this->unidad->clase_id,
            'nombre' => $this->unidad->nombre,
            'tipo' => $this->unidad->tipo,
            'consejeros' => $this->unidad->relationLoaded('consejeros')
                ? UserResource::collection($this->unidad->consejeros)
                : [],
            'activo' => $this->unidad->activo,
            'createdAt' => $this->unidad->created_at?->toISOString(),
            'updatedAt' => $this->unidad->updated_at?->toISOString(),
        ];
    }
}
