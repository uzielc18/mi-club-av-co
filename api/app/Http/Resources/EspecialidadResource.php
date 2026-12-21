<?php

namespace App\Http\Resources;

use App\Enums\EspecialidadArea;
use App\Models\Especialidad;

class EspecialidadResource extends Resource
{
    public function __construct(private readonly Especialidad $especialidad)
    {
    }

    public function toArray(): array
    {
        $labels = EspecialidadArea::labels();

        return [
            'id' => $this->especialidad->id,
            'codigo' => $this->especialidad->codigo,
            'nombre' => $this->especialidad->nombre,
            'area' => $this->especialidad->area,
            'areaLabel' => $labels[$this->especialidad->area] ?? $this->especialidad->area,
            'claseId' => $this->especialidad->clase_id,
            'claseNombre' => $this->especialidad->relationLoaded('clase') && $this->especialidad->clase
                ? $this->especialidad->clase->nombre
                : null,
            'requisitos' => $this->especialidad->requisitos,
            'logotipo' => $this->especialidad->logotipo,
            'logotipoUrl' => $this->especialidad->logotipo
                ? '/api/v1/especialidades/'.$this->especialidad->id.'/logotipo'
                : null,
            'activo' => $this->especialidad->activo,
            'createdAt' => $this->especialidad->created_at?->toISOString(),
            'updatedAt' => $this->especialidad->updated_at?->toISOString(),
        ];
    }
}
