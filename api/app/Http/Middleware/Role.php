<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * Restringe el acceso por rol. Uso: 'role:ADMIN,INSTRUCTOR'.
 */
class Role
{
    public function handle(Request $request, Closure $next, string ...$roles)
    {
        $user = $request->user();

        if (! $user || ! in_array($user->rol, $roles, true)) {
            return response()->json(['message' => 'No autorizado para esta acción.'], 403);
        }

        return $next($request);
    }
}
