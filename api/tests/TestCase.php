<?php

namespace Tests;

use App\Models\User;
use App\Services\JwtService;
use Laravel\Lumen\Testing\TestCase as BaseTestCase;

abstract class TestCase extends BaseTestCase
{
    public function createApplication()
    {
        return require __DIR__.'/../bootstrap/app.php';
    }

    /**
     * Cabeceras HTTP para autenticar como un usuario dado (JWT).
     */
    protected function headersFor(User $user): array
    {
        $token = app(JwtService::class)->issueAccessToken($user);

        return [
            'Authorization' => 'Bearer '.$token,
            'Accept' => 'application/json',
        ];
    }
}
