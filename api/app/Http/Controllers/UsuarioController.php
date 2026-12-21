<?php

namespace App\Http\Controllers;

use App\Http\Requests\UserRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class UsuarioController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $this->authorize('viewAny', User::class);

        $user = $request->user();
        $query = User::query();

        // Un usuario no ADMIN (p. ej. DIRECTOR) solo ve los de su club.
        if ($user->club_id) {
            $query->where('club_id', $user->club_id);
        }

        if ($request->filled('rol')) {
            $query->where('rol', $request->query('rol'));
        }

        if ($request->filled('q')) {
            $query->where(function ($q) use ($request) {
                $q->where('nombre', 'like', '%'.$request->query('q').'%')
                    ->orWhere('apellido', 'like', '%'.$request->query('q').'%')
                    ->orWhere('email', 'like', '%'.$request->query('q').'%');
            });
        }

        $paginator = $query->orderBy('apellido')->paginate((int) $request->query('perPage', 30));

        return $this->respondCollection(
            UserResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $user = User::findOrFail($id);
        $this->authorize('view', $user);

        return $this->respondResource(new UserResource($user));
    }

    public function store(Request $request): JsonResponse
    {
        $this->authorize('create', User::class);

        $data = UserRequest::validate($request);

        $user = User::create([
            'nombre' => $data['nombre'],
            'apellido' => $data['apellido'],
            'email' => $data['email'],
            'password' => Hash::make($data['password']),
            'rol' => $data['rol'],
            'club_id' => $data['clubId'] ?? null,
            'telefono' => $data['telefono'] ?? null,
            'activo' => $data['activo'] ?? true,
        ]);

        return $this->respondResource(new UserResource($user), 201);
    }

    public function update(Request $request, string $id): JsonResponse
    {
        $user = User::findOrFail($id);
        $this->authorize('update', $user);

        $data = UserRequest::validate($request);

        $user->fill([
            'nombre' => $data['nombre'] ?? $user->nombre,
            'apellido' => $data['apellido'] ?? $user->apellido,
            'email' => $data['email'] ?? $user->email,
            'rol' => $data['rol'] ?? $user->rol,
            'club_id' => $data['clubId'] ?? $user->club_id,
            'telefono' => $data['telefono'] ?? $user->telefono,
            'activo' => $data['activo'] ?? $user->activo,
        ]);

        if (! empty($data['password'])) {
            $user->password = Hash::make($data['password']);
        }

        $user->save();

        return $this->respondResource(new UserResource($user));
    }

    public function destroy(string $id): JsonResponse
    {
        $user = User::findOrFail($id);
        $this->authorize('delete', $user);

        if ($user->id === request()->user()->id) {
            return response()->json(['message' => 'No podés eliminar tu propia cuenta.'], 409);
        }

        $user->delete();

        return response()->json(['message' => 'Usuario eliminado.']);
    }
}
