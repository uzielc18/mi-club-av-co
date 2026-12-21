<?php

namespace App\Http\Resources;

use App\Models\Poa;

class PoaResource extends Resource
{
    public function __construct(private readonly Poa $poa)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->poa->id,
            'clubId' => $this->poa->club_id,
            'anio' => $this->poa->anio,
            'objetivo' => $this->poa->objetivo,
            'metaParticipantes' => $this->poa->meta_participantes,
            'metaMiembros' => $this->poa->meta_miembros,
            'metaEstudiantesBiblia' => $this->poa->meta_estudiantes_biblia,
            'metaBautismos' => $this->poa->meta_bautismos,
            'estado' => $this->poa->estado,
            'actividadesCount' => $this->poa->actividades_count ?? null,
            'directiva' => $this->directiva(),
            'actividades' => $this->poa->relationLoaded('actividades')
                ? PoaActividadResource::collection($this->poa->actividades)
                : [],
            'createdAt' => $this->poa->created_at?->toISOString(),
            'updatedAt' => $this->poa->updated_at?->toISOString(),
        ];
    }

    private function directiva(): array
    {
        if (! $this->poa->relationLoaded('directiva')) {
            return [];
        }

        return $this->poa->directiva
            ->map(function ($d) {
                return [
                    'cargo' => $d->cargo,
                    'usuario' => $d->relationLoaded('usuario') && $d->usuario
                        ? (new UserResource($d->usuario))->toArray()
                        : null,
                ];
            })
            ->values()
            ->all();
    }
}
