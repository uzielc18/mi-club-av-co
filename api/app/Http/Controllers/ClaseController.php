<?php

namespace App\Http\Controllers;

use App\Enums\Rol;
use App\Http\Requests\ClaseRequest;
use App\Http\Resources\ClaseResource;
use App\Models\Clase;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ClaseController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Clase::class);

        $query = Clase::with('instructor');

        // Alcance por rol.
        $user = $request->user();
        if ($user->rol === Rol::DIRECTOR) {
            $query->where('club_id', $user->club_id);
        } elseif ($user->rol === Rol::INSTRUCTOR) {
            $query->where('instructor_id', $user->id);
        } elseif ($user->rol === Rol::CONSEJERO) {
            $query->whereHas('unidades.consejeros', fn ($q) => $q->where('usuario_id', $user->id));
        }

        if ($request->filled('clubId')) {
            $query->where('club_id', $request->query('clubId'));
        }

        if ($request->filled('q')) {
            $query->where('nombre', 'like', '%'.$request->query('q').'%');
        }

        $paginator = $query->orderBy('edad_min')->paginate((int) $request->query('perPage', 30));

        return $this->respondCollection(
            ClaseResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $clase = Clase::with('instructor')->findOrFail($id);
        $this->authorize('view', $clase);

        return $this->respondResource(new ClaseResource($clase));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', Clase::class);

        $data = ClaseRequest::validate($request);

        $clase = Clase::create([
            'club_id' => $data['clubId'],
            'nombre' => $data['nombre'],
            'edad_min' => $data['edadMin'],
            'edad_max' => $data['edadMax'],
            'instructor_id' => $data['instructorId'] ?? null,
            'activo' => $data['activo'] ?? true,
        ]);

        $clase->load('instructor');

        return $this->respondResource(new ClaseResource($clase), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $clase = Clase::findOrFail($id);
        $this->authorize('update', $clase);

        $data = ClaseRequest::validate($request);

        $clase->fill([
            'club_id' => $data['clubId'] ?? $clase->club_id,
            'nombre' => $data['nombre'] ?? $clase->nombre,
            'edad_min' => $data['edadMin'] ?? $clase->edad_min,
            'edad_max' => $data['edadMax'] ?? $clase->edad_max,
            'instructor_id' => $data['instructorId'] ?? $clase->instructor_id,
            'activo' => $data['activo'] ?? $clase->activo,
        ]);
        $clase->save();
        $clase->load('instructor');

        return $this->respondResource(new ClaseResource($clase));
    }

    public function destroy(string $id): JsonResponse
    {
        $clase = Clase::findOrFail($id);
        $this->authorize('delete', $clase);

        $clase->delete();

        return response()->json(['message' => 'Clase eliminada.']);
    }

    /**
     * Clases que el usuario autenticado puede gestionar/ver (para llenar detalles).
     * INSTRUCTOR → su clase · CONSEJERO → la clase de su unidad · DIRECTOR → su club · ADMIN → todas.
     */
    public function mine(Request $request): JsonResponse
    {
        $user = $request->user();
        $query = Clase::with('instructor');

        if ($user->rol === Rol::DIRECTOR) {
            $query->where('club_id', $user->club_id);
        } elseif ($user->rol === Rol::INSTRUCTOR) {
            $query->where('instructor_id', $user->id);
        } elseif ($user->rol === Rol::CONSEJERO) {
            $query->whereHas('unidades.consejeros', fn ($q) => $q->where('usuario_id', $user->id));
        } elseif ($user->rol !== Rol::ADMIN) {
            return $this->respondCollection([]);
        }

        $clases = $query->orderBy('nombre')->get();

        return $this->respondCollection(ClaseResource::collection($clases));
    }
}
