<?php

namespace App\Services;

use App\Models\User;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;

/**
 * Emisión y validación de tokens JWT (access + refresh).
 * Auth stateless: sin sesiones en servidor (ver docs/arquitectura.md).
 */
class JwtService
{
    public function issueAccessToken(User $user): string
    {
        return $this->encode($user, 'access', (int) config('jwt.ttl', 3600));
    }

    public function issueRefreshToken(User $user): string
    {
        return $this->encode($user, 'refresh', (int) config('jwt.refresh_ttl', 2592000));
    }

    private function encode(User $user, string $type, int $ttl): string
    {
        $now = time();

        $payload = [
            'iss' => config('jwt.issuer', 'rigel-api'),
            'sub' => $user->id,
            'rol' => $user->rol,
            'typ' => $type,
            'iat' => $now,
            'exp' => $now + $ttl,
        ];

        return JWT::encode($payload, config('jwt.secret'), config('jwt.algo', 'HS256'));
    }

    public function decode(string $token): object
    {
        return JWT::decode($token, new Key(config('jwt.secret'), config('jwt.algo', 'HS256')));
    }
}
