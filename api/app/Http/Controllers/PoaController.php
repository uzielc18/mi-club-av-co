<?php

namespace App\Http\Controllers;

use App\Http\Requests\PoaRequest;
use App\Http\Resources\PoaResource;
use App\Models\Poa;
use App\Services\PoaService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class PoaController extends Controller
{
    public function __construct(private readonly PoaService $poas)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Poa::class);

        $user = $request->user();
        $query = Poa::with('directiva.usuario')->withCount('actividades');

        // Alcance por club: un usuario no ADMIN solo ve el POA de su club.
        if ($user->club_id) {
            $query->where('club_id', $user->club_id);
        }

        if ($request->filled('anio')) {
            $query->where('anio', $request->query('anio'));
        }

        $paginator = $query->orderByDesc('anio')->paginate((int) $request->query('perPage', 20));

        return $this->respondCollection(
            PoaResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $poa = Poa::with(
            'directiva.usuario',
            'actividades.poa',
            'actividades.responsables',
            'actividades.detalles.clase',
            'actividades.detalles.clase.instructor',
            'actividades.detalles.clase.unidades.consejeros',
            'actividades.detalles.especialidad'
        )->findOrFail($id);
        $this->authorize('view', $poa);

        return $this->respondResource(new PoaResource($poa));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', Poa::class);

        $data = PoaRequest::validate($request);
        $user = $request->user();

        // Un usuario no ADMIN crea el POA de su propio club.
        $data['clubId'] = $user->club_id ?? ($data['clubId'] ?? null);

        if (! $data['clubId']) {
            throw ValidationException::withMessages(['clubId' => ['El club es requerido.']]);
        }

        $poa = $this->poas->create($data);
        $poa->load('directiva.usuario');

        return $this->respondResource(new PoaResource($poa), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $poa = Poa::findOrFail($id);
        $this->authorize('update', $poa);

        $poa = $this->poas->update($poa, PoaRequest::validate($request));
        $poa->load('directiva.usuario');

        return $this->respondResource(new PoaResource($poa));
    }

    public function destroy(string $id): JsonResponse
    {
        $poa = Poa::findOrFail($id);
        $this->authorize('delete', $poa);

        $poa->delete();

        return response()->json(['message' => 'POA eliminado.']);
    }
}
