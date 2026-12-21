<?php

namespace App\Http\Controllers;

use App\Enums\Rol;
use App\Http\Resources\Resource;
use Illuminate\Http\JsonResponse;
use Illuminate\Pagination\LengthAwarePaginator;
use Laravel\Lumen\Routing\Controller as BaseController;

abstract class Controller extends BaseController
{
    /**
     * Autoriza por política. El rol ADMIN (directiva) tiene acceso total.
     */
    public function authorize($ability, $arguments = [])
    {
        $user = request()->user();

        if (! $user) {
            abort(401, 'No autenticado.');
        }

        if ($user->rol === Rol::ADMIN) {
            return;
        }

        if (! $user->can($ability, $arguments)) {
            abort(403, 'No autorizado para esta acción.');
        }
    }

    protected function respondResource(Resource $resource, int $status = 200): JsonResponse
    {
        return response()->json(['data' => $resource->toArray()], $status);
    }

    protected function respondCollection(array $data, ?LengthAwarePaginator $paginator = null): JsonResponse
    {
        $payload = ['data' => $data];

        if ($paginator) {
            $payload['meta'] = [
                'currentPage' => $paginator->currentPage(),
                'lastPage' => $paginator->lastPage(),
                'perPage' => $paginator->perPage(),
                'total' => $paginator->total(),
            ];
        }

        return response()->json($payload);
    }
}
