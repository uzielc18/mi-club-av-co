<?php

namespace App\Http\Controllers;

use App\Http\Requests\LoginRequest;
use App\Http\Requests\RefreshTokenRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Resources\UserResource;
use App\Models\User;
use App\Services\AuthService;
use App\Services\JwtService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Throwable;

class AuthController extends Controller
{
    public function __construct(
        private readonly AuthService $auth,
        private readonly JwtService $jwt,
    ) {
    }

    public function login(Request $request): JsonResponse
    {
        $data = LoginRequest::validate($request);
        $payload = $this->auth->login($data['email'], $data['password']);

        return response()->json($this->authPayload($payload['user']));
    }

    public function register(Request $request): JsonResponse
    {
        $payload = $this->auth->register(RegisterRequest::validate($request));

        return response()->json($this->authPayload($payload['user']), 201);
    }

    public function refresh(Request $request): JsonResponse
    {
        $token = RefreshTokenRequest::validate($request)['refreshToken'];

        try {
            $payload = $this->jwt->decode($token);
        } catch (Throwable) {
            return response()->json(['message' => 'Refresh token inválido o expirado.'], 401);
        }

        if (($payload->typ ?? null) !== 'refresh') {
            return response()->json(['message' => 'Token no válido para refrescar.'], 401);
        }

        $user = User::find($payload->sub ?? null);

        if (! $user || ! $user->activo) {
            return response()->json(['message' => 'Usuario no encontrado o inactivo.'], 401);
        }

        return response()->json(['accessToken' => $this->jwt->issueAccessToken($user)]);
    }

    public function logout(): JsonResponse
    {
        // JWT stateless: el cierre de sesión se resuelve en el cliente descartando el token.
        return response()->json(['message' => 'Sesión cerrada.']);
    }

    public function me(Request $request): JsonResponse
    {
        return $this->respondResource(new UserResource($request->user()));
    }

    private function authPayload(User $user): array
    {
        return [
            'user' => (new UserResource($user))->toArray(),
            'accessToken' => $this->jwt->issueAccessToken($user),
            'refreshToken' => $this->jwt->issueRefreshToken($user),
        ];
    }
}
