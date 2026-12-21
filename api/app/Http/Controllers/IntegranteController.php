<?php

namespace App\Http\Controllers;

use App\Enums\Rol;
use App\Http\Requests\IntegranteRequest;
use App\Http\Resources\IntegranteResource;
use App\Models\Integrante;
use App\Models\Unidad;
use App\Services\IntegranteService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class IntegranteController extends Controller
{
    public function __construct(private readonly IntegranteService $integrantes)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Integrante::class);

        $query = Integrante::query();

        // Alcance por rol.
        $user = $request->user();
        if ($user->rol === Rol::DIRECTOR) {
            $query->whereHas('unidad.clase', fn ($q) => $q->where('club_id', $user->club_id));
        } elseif ($user->rol === Rol::INSTRUCTOR) {
            $query->whereHas('unidad.clase', fn ($q) => $q->where('instructor_id', $user->id));
        } elseif ($user->rol === Rol::CONSEJERO) {
            $query->whereHas('unidad.consejeros', fn ($q) => $q->where('usuario_id', $user->id));
        }

        if ($request->filled('unidadId')) {
            $query->where('unidad_id', $request->query('unidadId'));
        }

        if ($request->filled('claseId')) {
            $query->whereHas('unidad', fn ($q) => $q->where('clase_id', $request->query('claseId')));
        }

        if ($request->filled('q')) {
            $query->where(function ($q) use ($request) {
                $q->where('nombre', 'like', '%'.$request->query('q').'%')
                    ->orWhere('apellido', 'like', '%'.$request->query('q').'%');
            });
        }

        $paginator = $query->orderBy('apellido')->paginate((int) $request->query('perPage', 50));

        return $this->respondCollection(
            IntegranteResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $integrante = Integrante::findOrFail($id);
        $this->authorize('view', $integrante);

        return $this->respondResource(new IntegranteResource($integrante));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', Integrante::class);

        $data = IntegranteRequest::validate($request);
        $unidad = Unidad::findOrFail($data['unidadId']);

        $mapped = $this->mapData($data);
        $mapped['created_by'] = $request->user()->id;

        $integrante = $this->integrantes->create($unidad, $mapped);

        return $this->respondResource(new IntegranteResource($integrante), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $integrante = Integrante::findOrFail($id);
        $this->authorize('update', $integrante);

        $integrante = $this->integrantes->update($integrante, $this->mapData(IntegranteRequest::validate($request)));

        return $this->respondResource(new IntegranteResource($integrante));
    }

    public function destroy(string $id): JsonResponse
    {
        $integrante = Integrante::findOrFail($id);
        $this->authorize('delete', $integrante);

        // Borrado lógico: se desactiva para preservar historial (asistencia, checklist).
        $integrante->update(['activo' => false]);

        return response()->json(['message' => 'Integrante desactivado.']);
    }

    private function mapData(array $data): array
    {
        $map = [
            'unidadId' => 'unidad_id',
            'nombre' => 'nombre',
            'apellido' => 'apellido',
            'fechaNacimiento' => 'fecha_nacimiento',
            'genero' => 'genero',
            'activo' => 'activo',
        ];

        $mapped = [];
        foreach ($map as $camel => $snake) {
            if (array_key_exists($camel, $data)) {
                $mapped[$snake] = $data[$camel];
            }
        }

        return $mapped;
    }
}
