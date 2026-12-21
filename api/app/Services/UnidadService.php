<?php

namespace App\Services;

use App\Enums\Rol;
use App\Models\Unidad;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

/**
 * Reglas de dominio de unidades: creación/edición con sus consejeros.
 * Cada unidad tiene exactamente 2 consejeros (usuarios con rol CONSEJERO).
 */
class UnidadService
{
    public function create(array $data): Unidad
    {
        return DB::transaction(function () use ($data) {
            $consejeroIds = $data['consejeroIds'] ?? [];
            $this->validateConsejeros($consejeroIds);

            $unidad = Unidad::create([
                'clase_id' => $data['claseId'],
                'nombre' => $data['nombre'],
                'tipo' => $data['tipo'],
                'activo' => $data['activo'] ?? true,
                'created_by' => $data['created_by'] ?? null,
            ]);

            $unidad->consejeros()->sync($consejeroIds);

            return $unidad;
        });
    }

    public function update(Unidad $unidad, array $data): Unidad
    {
        return DB::transaction(function () use ($unidad, $data) {
            $unidad->fill([
                'clase_id' => $data['claseId'] ?? $unidad->clase_id,
                'nombre' => $data['nombre'] ?? $unidad->nombre,
                'tipo' => $data['tipo'] ?? $unidad->tipo,
                'activo' => $data['activo'] ?? $unidad->activo,
            ]);
            $unidad->save();

            if (array_key_exists('consejeroIds', $data)) {
                $this->validateConsejeros($data['consejeroIds']);
                $unidad->consejeros()->sync($data['consejeroIds']);
            }

            return $unidad;
        });
    }

    private function validateConsejeros(array $userIds): void
    {
        $userIds = array_values(array_unique($userIds));

        if (count($userIds) !== 2) {
            throw ValidationException::withMessages([
                'consejeroIds' => ['Cada unidad debe tener exactamente 2 consejeros.'],
            ]);
        }

        $validos = User::whereIn('id', $userIds)
            ->where('rol', Rol::CONSEJERO)
            ->count();

        if ($validos !== 2) {
            throw ValidationException::withMessages([
                'consejeroIds' => ['Los consejeros deben ser usuarios existentes con rol CONSEJERO.'],
            ]);
        }
    }
}
