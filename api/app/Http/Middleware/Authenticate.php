<?php

namespace App\Http\Middleware;

use App\Models\User;
use App\Services\JwtService;
use Closure;
use Illuminate\Http\Request;
use Throwable;

/**
 * Valida el token JWT (access) y resuelve el usuario autenticado.
 * El usuario queda disponible vía $request->user() y Auth::user().
 */
class Authenticate
{
    public function handle(Request $request, Closure $next)
    {
        $token = $this->bearerToken($request);

        if (! $token) {
            return response()->json(['message' => 'No autenticado.'], 401);
        }

        try {
            $payload = app(JwtService::class)->decode($token);
        } catch (Throwable) {
            return response()->json(['message' => 'Token inválido o expirado.'], 401);
        }

        if (($payload->typ ?? null) !== 'access') {
            return response()->json(['message' => 'El token no es válido para autenticación.'], 401);
        }

        /** @var User|null $user */
        $user = User::find($payload->sub ?? null);

        if (! $user || ! $user->activo) {
            return response()->json(['message' => 'Usuario no encontrado o inactivo.'], 401);
        }

        $request->setUserResolver(fn () => $user);

        return $next($request);
    }

    private function bearerToken(Request $request): ?string
    {
        $header = $request->header('Authorization', '');

        if (preg_match('/Bearer\s+(.+)/i', $header, $matches)) {
            return trim($matches[1]);
        }

        return null;
    }
}
