<?php

namespace App\Services;

use App\Models\Poa;
use Illuminate\Support\Facades\DB;

/**
 * Lógica de dominio del POA: creación/edición con su directiva.
 */
class PoaService
{
    public function create(array $data): Poa
    {
        return DB::transaction(function () use ($data) {
            $poa = Poa::create([
                'club_id' => $data['clubId'],
                'anio' => $data['anio'],
                'objetivo' => $data['objetivo'] ?? null,
                'meta_participantes' => $data['metaParticipantes'] ?? 0,
                'meta_miembros' => $data['metaMiembros'] ?? 0,
                'meta_estudiantes_biblia' => $data['metaEstudiantesBiblia'] ?? 0,
                'meta_bautismos' => $data['metaBautismos'] ?? 0,
                'estado' => $data['estado'] ?? 'borrador',
            ]);

            $this->syncDirectiva($poa, $data['directiva'] ?? []);

            return $poa;
        });
    }

    public function update(Poa $poa, array $data): Poa
    {
        return DB::transaction(function () use ($poa, $data) {
            $poa->fill([
                'anio' => $data['anio'] ?? $poa->anio,
                'objetivo' => $data['objetivo'] ?? $poa->objetivo,
                'meta_participantes' => $data['metaParticipantes'] ?? $poa->meta_participantes,
                'meta_miembros' => $data['metaMiembros'] ?? $poa->meta_miembros,
                'meta_estudiantes_biblia' => $data['metaEstudiantesBiblia'] ?? $poa->meta_estudiantes_biblia,
                'meta_bautismos' => $data['metaBautismos'] ?? $poa->meta_bautismos,
                'estado' => $data['estado'] ?? $poa->estado,
            ]);
            $poa->save();

            if (array_key_exists('directiva', $data)) {
                $this->syncDirectiva($poa, $data['directiva']);
            }

            return $poa;
        });
    }

    /**
     * Reemplaza la directiva del POA por la lista enviada.
     * Formato: [['cargo' => 'directora', 'usuarioId' => 'uuid'], ...]
     */
    private function syncDirectiva(Poa $poa, array $directiva): void
    {
        $poa->directiva()->delete();

        foreach ($directiva as $item) {
            $poa->directiva()->create([
                'cargo' => $item['cargo'],
                'usuario_id' => $item['usuarioId'],
            ]);
        }
    }
}
