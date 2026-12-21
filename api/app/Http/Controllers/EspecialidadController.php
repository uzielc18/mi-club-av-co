<?php

namespace App\Http\Controllers;

use App\Enums\Rol;
use App\Http\Resources\EspecialidadResource;
use App\Models\Clase;
use App\Models\Especialidad;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class EspecialidadController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = Especialidad::with('clase');

        if ($request->filled('area')) {
            $query->where('area', $request->query('area'));
        }

        if ($request->filled('claseId')) {
            $query->where('clase_id', $request->query('claseId'));
        }

        if ($request->filled('q')) {
            $q = $request->query('q');
            $query->where(function ($sub) use ($q) {
                $sub->where('nombre', 'like', '%'.$q.'%')
                    ->orWhere('codigo', 'like', '%'.$q.'%');
            });
        }

        $paginator = $query->orderBy('area')->orderBy('codigo')->paginate((int) $request->query('perPage', 100));

        return $this->respondCollection(
            EspecialidadResource::collection($paginator->getCollection()),
            $paginator
        );
    }

    public function show(string $id): JsonResponse
    {
        $especialidad = Especialidad::with('clase')->findOrFail($id);

        return $this->respondResource(new EspecialidadResource($especialidad));
    }

    /** Actualiza requisitos, clase y metadatos. Solo ADMIN/DIRECTOR. */
    public function update(Request $request, string $id): JsonResponse
    {
        $especialidad = Especialidad::findOrFail($id);

        $user = $request->user();
        if (! in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true)) {
            abort(403, 'No autorizado para editar especialidades.');
        }

        $data = $request->only(['nombre', 'area', 'claseId', 'requisitos', 'activo']);

        $fill = [
            'nombre' => $data['nombre'] ?? $especialidad->nombre,
            'area' => $data['area'] ?? $especialidad->area,
            'requisitos' => $data['requisitos'] ?? $especialidad->requisitos,
            'activo' => $data['activo'] ?? $especialidad->activo,
        ];

        if (array_key_exists('claseId', $data)) {
            $claseId = ($data['claseId'] === '' || $data['claseId'] === null) ? null : $data['claseId'];
            if ($claseId !== null && ! Clase::where('id', $claseId)->exists()) {
                throw ValidationException::withMessages(['claseId' => ['Clase inválida.']]);
            }
            $fill['clase_id'] = $claseId;
        }

        $especialidad->update($fill);
        $especialidad->load('clase');

        return $this->respondResource(new EspecialidadResource($especialidad));
    }

    /** Sube el logotipo (insignia) de una especialidad. Solo ADMIN/DIRECTOR. */
    public function uploadLogotipo(Request $request, string $id): JsonResponse
    {
        $especialidad = Especialidad::findOrFail($id);

        $user = $request->user();
        if (! in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true)) {
            abort(403, 'No autorizado para subir el logotipo.');
        }

        if (! $request->hasFile('logotipo')) {
            throw ValidationException::withMessages(['logotipo' => ['Debe enviar una imagen.']]);
        }

        $file = $request->file('logotipo');
        $ext = strtolower($file->getClientOriginalExtension());

        if (! in_array($ext, ['jpg', 'jpeg', 'png', 'webp', 'svg'], true)) {
            throw ValidationException::withMessages(['logotipo' => ['Formato no permitido (jpg, png, webp, svg).']]);
        }

        $dir = storage_path('app/public/especialidades');
        if (! is_dir($dir)) {
            mkdir($dir, 0775, true);
        }

        $filename = Str::slug($especialidad->codigo).'.'.$ext;
        $file->move($dir, $filename);

        $especialidad->update(['logotipo' => $filename]);
        $especialidad->load('clase');

        return $this->respondResource(new EspecialidadResource($especialidad));
    }

    /** Sirve el logotipo almacenado. */
    public function showLogotipo(string $id)
    {
        $especialidad = Especialidad::findOrFail($id);

        if (! $especialidad->logotipo) {
            abort(404);
        }

        $path = storage_path('app/public/especialidades/'.$especialidad->logotipo);

        if (! file_exists($path)) {
            abort(404);
        }

        return response()->file($path);
    }
}
