<?php

namespace Tests;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Laravel\Lumen\Testing\DatabaseMigrations;

class AuthTest extends TestCase
{
    use DatabaseMigrations;

    public function test_login_devuelve_tokens(): void
    {
        User::factory()->create([
            'email' => 'padre@test.org',
            'password' => Hash::make('password'),
        ]);

        $response = $this->json('POST', '/api/v1/auth/login', [
            'email' => 'padre@test.org',
            'password' => 'password',
        ]);
        $response->assertResponseStatus(200);
        $response->seeJsonStructure(['user', 'accessToken', 'refreshToken']);
    }

    public function test_login_con_credenciales_invalidas_falla(): void
    {
        User::factory()->create([
            'email' => 'padre@test.org',
            'password' => Hash::make('password'),
        ]);

        $this->json('POST', '/api/v1/auth/login', [
            'email' => 'padre@test.org',
            'password' => 'incorrecta',
        ])->assertResponseStatus(422);
    }

    public function test_me_requiere_token(): void
    {
        $this->get('/api/v1/auth/me')->assertResponseStatus(401);
    }

    public function test_me_devuelve_el_usuario_autenticado(): void
    {
        $user = User::factory()->create();

        $response = $this->json('GET', '/api/v1/auth/me', [], $this->headersFor($user));
        $response->assertResponseStatus(200);
        $response->seeJson(['email' => $user->email]);
    }
}
