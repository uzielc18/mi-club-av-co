<?php

namespace App\Http\Controllers;

use App\Http\Requests\PoaActividadRequest;
use App\Http\Requests\PoaActividadDetalleRequest;
use App\Http\Resources\PoaActividadResource;
use App\Http\Resources\PoaActividadDetalleResource;
use App\Models\Clase;
use App\Models\Poa;
use App\Models\PoaActividad;
use App\Models\PoaActividadDetalle;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class PoaActividadController extends Controller
{
    public function store(Request $request, string $poaId): JsonResponse
    {
        $poa = Poa::findOrFail($poaId);
        $this->authorize('update', $poa);

        $data = PoaActividadRequest::validate($request);

        $actividad = PoaActividad::create([
            'poa_id' => $poa->id,
            'tipo' => $data['tipo'] ?? 'general',
            'mes' => $data['mes'],
            'dia_inicio' => $data['diaInicio'],
            'dia_fin' => $data['diaFin'] ?? null,
            'nombre' => $data['nombre'],
            'responsable_clave' => $data['responsableClave'] ?? null,
            'detalle' => $data['detalle'] ?? null,
            'presupuesto_estimado' => $data['presupuestoEstimado'] ?? 0,
        ]);

        $this->syncResponsables($actividad, $data['responsableIds'] ?? []);

        $actividad->load('responsables');

        return $this->respondResource(new PoaActividadResource($actividad), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $actividad = PoaActividad::with('poa')->findOrFail($id);
        $this->authorize('update', $actividad->poa);

        $data = PoaActividadRequest::validate($request);

        $actividad->fill([
            'tipo' => $data['tipo'] ?? $actividad->tipo,
            'mes' => $data['mes'] ?? $actividad->mes,
            'dia_inicio' => $data['diaInicio'] ?? $actividad->dia_inicio,
            'dia_fin' => $data['diaFin'] ?? $actividad->dia_fin,
            'nombre' => $data['nombre'] ?? $actividad->nombre,
            'responsable_clave' => $data['responsableClave'] ?? $actividad->responsable_clave,
            'detalle' => $data['detalle'] ?? $actividad->detalle,
            'presupuesto_estimado' => $data['presupuestoEstimado'] ?? $actividad->presupuesto_estimado,
        ]);
        $actividad->save();

        if (array_key_exists('responsableIds', $data)) {
            $this->syncResponsables($actividad, $data['responsableIds']);
        }

        $actividad->load('responsables');

        return $this->respondResource(new PoaActividadResource($actividad));
    }

    public function destroy(string $id): JsonResponse
    {
        $actividad = PoaActividad::with('poa')->findOrFail($id);
        $this->authorize('update', $actividad->poa);

        $actividad->delete();

        return response()->json(['message' => 'Actividad eliminada.']);
    }

    private function syncResponsables(PoaActividad $actividad, array $userIds): void
    {
        $actividad->responsables()->sync(array_values(array_unique($userIds)));
    }

    /**
     * Crea/actualiza el detalle (especialidad) de una clase en una actividad regular.
     * La especialidad consume `numSesiones` domingos consecutivos (actividades regulares)
     * a partir de la actividad indicada, y esos domingos no pueden reusarse.
     */
    public function saveDetalle(Request $request, string $actividadId): JsonResponse
    {
        $actividad = PoaActividad::with('poa')->findOrFail($actividadId);

        $data = PoaActividadDetalleRequest::validate($request);
        $clase = Clase::findOrFail($data['claseId']);

        $user = $request->user();
        if (! $user->puedeGestionarClase($clase) || $clase->club_id !== $actividad->poa->club_id) {
            abort(403, 'No autorizado para esta clase.');
        }

        $numSesiones = (int) $data['numSesiones'];

        // Domingos (actividades regulares) del POA en orden cronológico.
        $regulares = $this->regularesEnOrden($actividad->poa);

        $idx = $regulares->search(fn ($a) => $a->id === $actividad->id);
        if ($idx === false) {
            throw ValidationException::withMessages(['actividadId' => ['La actividad debe ser de tipo regular.']]);
        }

        $consumidos = $regulares->slice($idx, $numSesiones);
        if ($consumidos->count() < $numSesiones) {
            throw ValidationException::withMessages(['numSesiones' => ['No hay suficientes domingos disponibles a partir de esta fecha.']]);
        }

        $consumidosIds = $consumidos->pluck('id')->all();

        // Conflicto: otro detalle de la misma clase ya usa alguno de esos domingos.
        $conflicto = PoaActividadDetalle::where('clase_id', $clase->id)
            ->where('actividad_id', '!=', $actividad->id)
            ->get()
            ->first(function ($d) use ($regulares, $consumidosIds) {
                $didx = $regulares->search(fn ($a) => $a->id === $d->actividad_id);
                if ($didx === false) {
                    return false;
                }
                $rango = $regulares->slice($didx, (int) $d->num_sesiones)->pluck('id')->all();

                return count(array_intersect($rango, $consumidosIds)) > 0;
            });

        if ($conflicto) {
            throw ValidationException::withMessages(['numSesiones' => ['Uno de esos domingos ya está asignado a otra especialidad.']]);
        }

        $detalle = PoaActividadDetalle::updateOrCreate(
            ['actividad_id' => $actividad->id, 'clase_id' => $clase->id],
            [
                'especialidad_id' => $data['especialidadId'],
                'num_sesiones' => $numSesiones,
                'responsable_clave' => $data['responsableClave'] ?? 'instructor',
            ]
        );

        $detalle->load('especialidad', 'clase.instructor', 'clase.unidades.consejeros');

        return $this->respondResource(new PoaActividadDetalleResource($detalle));
    }

    /** Actividades regulares del POA ordenadas cronológicamente (mes + día). */
    private function regularesEnOrden(Poa $poa)
    {
        return $poa->actividades()
            ->where('tipo', 'regular')
            ->get()
            ->sortBy(fn ($a) => [$a->mesNumero(), (int) $a->dia_inicio])
            ->values();
    }

    public function destroyDetalle(Request $request, string $actividadId, string $claseId): JsonResponse
    {
        $actividad = PoaActividad::with('poa')->findOrFail($actividadId);
        $clase = Clase::findOrFail($claseId);

        $user = $request->user();
        if (! $user->puedeGestionarClase($clase) || $clase->club_id !== $actividad->poa->club_id) {
            abort(403, 'No autorizado para esta clase.');
        }

        PoaActividadDetalle::where('actividad_id', $actividad->id)
            ->where('clase_id', $clase->id)
            ->delete();

        return response()->json(['message' => 'Detalle eliminado.']);
    }
}
