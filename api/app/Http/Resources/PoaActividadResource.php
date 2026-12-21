<?php

namespace App\Http\Resources;

use App\Models\PoaActividad;

class PoaActividadResource extends Resource
{
    public function __construct(private readonly PoaActividad $actividad)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->actividad->id,
            'poaId' => $this->actividad->poa_id,
            'tipo' => $this->actividad->tipo,
            'mes' => $this->actividad->mes,
            'diaInicio' => $this->actividad->dia_inicio,
            'diaFin' => $this->actividad->dia_fin,
            'fechaInicio' => $this->actividad->fechaInicioCompleta(),
            'fechaFin' => $this->actividad->fechaFinCompleta(),
            'diaSemana' => $this->diaSemana($this->actividad->fechaInicioCompleta()),
            'nombre' => $this->actividad->nombre,
            'responsableClave' => $this->actividad->responsable_clave,
            'detalle' => $this->actividad->detalle,
            'presupuestoEstimado' => (float) $this->actividad->presupuesto_estimado,
            'responsables' => $this->actividad->relationLoaded('responsables')
                ? UserResource::collection($this->actividad->responsables)
                : [],
            'detalles' => $this->actividad->relationLoaded('detalles')
                ? PoaActividadDetalleResource::collection($this->actividad->detalles)
                : [],
            'createdAt' => $this->actividad->created_at?->toISOString(),
            'updatedAt' => $this->actividad->updated_at?->toISOString(),
        ];
    }

    private function diaSemana(?string $fecha): ?string
    {
        if (! $fecha) {
            return null;
        }

        $dias = ['domingo', 'lunes', 'martes', 'miércoles', 'jueves', 'viernes', 'sábado'];
        $ts = strtotime($fecha);

        return $ts === false ? null : $dias[(int) date('w', $ts)];
    }
}
