<?php

namespace App\Http\Resources;

use App\Models\PoaActividadDetalle;

class PoaActividadDetalleResource extends Resource
{
    public function __construct(private readonly PoaActividadDetalle $detalle)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->detalle->id,
            'actividadId' => $this->detalle->actividad_id,
            'claseId' => $this->detalle->clase_id,
            'claseNombre' => $this->detalle->relationLoaded('clase') && $this->detalle->clase
                ? $this->detalle->clase->nombre
                : null,
            'especialidadId' => $this->detalle->especialidad_id,
            'especialidad' => $this->detalle->relationLoaded('especialidad') && $this->detalle->especialidad
                ? $this->detalle->especialidad->nombre
                : null,
            'especialidadCodigo' => $this->detalle->relationLoaded('especialidad') && $this->detalle->especialidad
                ? $this->detalle->especialidad->codigo
                : null,
            'numSesiones' => $this->detalle->num_sesiones,
            'responsableClave' => $this->detalle->responsable_clave,
            'responsables' => $this->responsables(),
            'createdAt' => $this->detalle->created_at?->toISOString(),
            'updatedAt' => $this->detalle->updated_at?->toISOString(),
        ];
    }

    /**
     * Resuelve el responsable a personas reales:
     * - instructor → el instructor de la clase.
     * - consejeros → los consejeros de las unidades de la clase.
     */
    private function responsables(): array
    {
        $clase = $this->detalle->relationLoaded('clase') ? $this->detalle->clase : null;
        if (! $clase) {
            return [];
        }

        if ($this->detalle->responsable_clave === 'instructor') {
            $instructor = $clase->relationLoaded('instructor') ? $clase->instructor : null;

            return $instructor ? [(new UserResource($instructor))->toArray()] : [];
        }

        // consejeros de las unidades de la clase (sin duplicados)
        $result = [];
        $vistos = [];

        if (! $clase->relationLoaded('unidades')) {
            return [];
        }

        foreach ($clase->unidades as $unidad) {
            if (! $unidad->relationLoaded('consejeros')) {
                continue;
            }
            foreach ($unidad->consejeros as $consejero) {
                if (! isset($vistos[$consejero->id])) {
                    $vistos[$consejero->id] = true;
                    $result[] = (new UserResource($consejero))->toArray();
                }
            }
        }

        return $result;
    }
}
