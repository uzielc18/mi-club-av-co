<?php

namespace App\Http\Controllers;

use App\Http\Requests\ClubRequest;
use App\Http\Resources\ClubResource;
use App\Models\Club;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class ClubController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', Club::class);

        $query = Club::query();

        // Alcance: un usuario no ADMIN solo ve su club.
        $user = $request->user();
        if ($user->club_id) {
            $query->where('id', $user->club_id);
        }

        if ($request->filled('tipo')) {
            $query->where('tipo', $request->query('tipo'));
        }

        if ($request->filled('q')) {
            $query->where('nombre', 'like', '%'.$request->query('q').'%');
        }

        $paginator = $query->orderBy('nombre')->paginate((int) $request->query('perPage', 15));

        return $this->respondCollection(
            ClubResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $club = Club::findOrFail($id);
        $this->authorize('view', $club);

        return $this->respondResource(new ClubResource($club));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', Club::class);

        $data = ClubRequest::validate($request);

        $club = Club::create([
            'nombre' => $data['nombre'],
            'tipo' => $data['tipo'],
            'activo' => $data['activo'] ?? true,
        ]);

        return $this->respondResource(new ClubResource($club), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $club = Club::findOrFail($id);
        $this->authorize('update', $club);

        $data = ClubRequest::validate($request);

        $club->fill([
            'nombre' => $data['nombre'] ?? $club->nombre,
            'tipo' => $data['tipo'] ?? $club->tipo,
            'activo' => $data['activo'] ?? $club->activo,
        ]);
        $club->save();

        return $this->respondResource(new ClubResource($club));
    }

    public function destroy(string $id): JsonResponse
    {
        $club = Club::findOrFail($id);
        $this->authorize('delete', $club);

        $club->delete();

        return response()->json(['message' => 'Club eliminado.']);
    }
}
