<?php

namespace App\Http\Controllers;

use App\Enums\Rol;
use App\Http\Requests\UnidadRequest;
use App\Http\Resources\UnidadResource;
use App\Models\Unidad;
use App\Services\UnidadService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class UnidadController extends Controller
{
    public function __construct(private readonly UnidadService $unidades)
    {
    }

    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Unidad::class);

        $query = Unidad::with('consejeros');

        // Alcance por rol.
        $user = $request->user();
        if ($user->rol === Rol::DIRECTOR) {
            $query->whereHas('clase', fn ($q) => $q->where('club_id', $user->club_id));
        } elseif ($user->rol === Rol::INSTRUCTOR) {
            $query->whereHas('clase', fn ($q) => $q->where('instructor_id', $user->id));
        } elseif ($user->rol === Rol::CONSEJERO) {
            $query->whereHas('consejeros', fn ($q) => $q->where('usuario_id', $user->id));
        }

        if ($request->filled('claseId')) {
            $query->where('clase_id', $request->query('claseId'));
        }

        if ($request->filled('q')) {
            $query->where('nombre', 'like', '%'.$request->query('q').'%');
        }

        $paginator = $query->orderBy('nombre')->paginate((int) $request->query('perPage', 50));

        return $this->respondCollection(
            UnidadResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $unidad = Unidad::with('consejeros')->findOrFail($id);
        $this->authorize('view', $unidad);

        return $this->respondResource(new UnidadResource($unidad));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', Unidad::class);

        $data = UnidadRequest::validate($request);
        $data['created_by'] = $request->user()->id;
        $unidad = $this->unidades->create($data);
        $unidad->load('consejeros');

        return $this->respondResource(new UnidadResource($unidad), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $unidad = Unidad::findOrFail($id);
        $this->authorize('update', $unidad);

        $unidad = $this->unidades->update($unidad, UnidadRequest::validate($request));
        $unidad->load('consejeros');

        return $this->respondResource(new UnidadResource($unidad));
    }

    public function destroy(string $id): JsonResponse
    {
        $unidad = Unidad::findOrFail($id);
        $this->authorize('delete', $unidad);

        $unidad->delete();

        return response()->json(['message' => 'Unidad eliminada.']);
    }
}
