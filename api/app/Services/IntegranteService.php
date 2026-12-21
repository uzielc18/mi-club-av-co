<?php

namespace App\Services;

use App\Models\Integrante;
use App\Models\Unidad;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Reglas de dominio de integrantes: máximo 12 activos por unidad.
 * La validación es transaccional y bloquea la fila de la unidad para
 * serializar inserciones concurrentes (evita superar el cupo por carrera).
 */
class IntegranteService
{
    public function create(Unidad $unidad, array $data): Integrante
    {
        return DB::transaction(function () use ($unidad, $data) {
            $this->assertCapacity($unidad);

            return Integrante::create($data + [
                'unidad_id' => $unidad->id,
                'activo' => true,
                'created_by' => $data['created_by'] ?? null,
            ]);
        });
    }

    public function update(Integrante $integrante, array $data): Integrante
    {
        return DB::transaction(function () use ($integrante, $data) {
            $nuevaUnidadId = $data['unidad_id'] ?? $integrante->unidad_id;

            if ($nuevaUnidadId !== $integrante->unidad_id) {
                $this->assertCapacity(Unidad::findOrFail($nuevaUnidadId));
            }

            $integrante->fill($data);
            $integrante->save();

            return $integrante;
        });
    }

    private function assertCapacity(Unidad $unidad): void
    {
        // Bloquea la fila de la unidad para serializar altas concurrentes.
        Unidad::whereKey($unidad->id)->lockForUpdate()->first();

        $count = Integrante::where('unidad_id', $unidad->id)
            ->where('activo', true)
            ->count();

        if ($count >= Unidad::MAX_INTEGRANTES) {
            throw ValidationException::withMessages([
                'unidadId' => ['La unidad ya alcanzó el máximo de '.Unidad::MAX_INTEGRANTES.' integrantes activos.'],
            ]);
        }
    }
}
