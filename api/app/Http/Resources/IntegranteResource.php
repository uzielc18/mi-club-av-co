<?php

namespace App\Http\Resources;

use App\Models\Integrante;

class IntegranteResource extends Resource
{
    public function __construct(private readonly Integrante $integrante)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->integrante->id,
            'unidadId' => $this->integrante->unidad_id,
            'nombre' => $this->integrante->nombre,
            'apellido' => $this->integrante->apellido,
            'fechaNacimiento' => $this->integrante->fecha_nacimiento?->format('Y-m-d'),
            'genero' => $this->integrante->genero,
            'activo' => $this->integrante->activo,
            'createdAt' => $this->integrante->created_at?->toISOString(),
            'updatedAt' => $this->integrante->updated_at?->toISOString(),
        ];
    }
}
