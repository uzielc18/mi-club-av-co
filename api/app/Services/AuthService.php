<?php

namespace App\Services;

use App\Enums\Rol;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

/**
 * Registro y login de usuarios. Emite los tokens JWT correspondientes.
 */
class AuthService
{
    public function __construct(private readonly JwtService $jwt)
    {
    }

    public function login(string $email, string $password): array
    {
        $user = User::where('email', $email)->first();

        if (! $user || ! Hash::check($password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Credenciales inválidas.'],
            ]);
        }

        if (! $user->activo) {
            throw ValidationException::withMessages([
                'email' => ['La cuenta está inactiva. Contactá a la directiva.'],
            ]);
        }

        return $this->tokenPayload($user);
    }

    public function register(array $data): array
    {
        $user = User::create([
            'nombre' => $data['nombre'],
            'apellido' => $data['apellido'],
            'email' => $data['email'],
            'password' => Hash::make($data['password']),
            'rol' => Rol::PADRE,
            'activo' => true,
        ]);

        return $this->tokenPayload($user);
    }

    private function tokenPayload(User $user): array
    {
        return [
            'user' => $user,
            'access_token' => $this->jwt->issueAccessToken($user),
            'refresh_token' => $this->jwt->issueRefreshToken($user),
        ];
    }
}
