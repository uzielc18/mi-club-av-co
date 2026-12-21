<?php

namespace Tests;

use App\Models\User;
use Laravel\Lumen\Testing\DatabaseMigrations;

class AuthorizationTest extends TestCase
{
    use DatabaseMigrations;

    public function test_padre_no_puede_crear_un_club(): void
    {
        $padre = User::factory()->padre()->create();

        $this->json('POST', '/api/v1/clubes', [
            'nombre' => 'Club Nuevo',
            'tipo' => 'conquistadores',
        ], $this->headersFor($padre))
            ->assertResponseStatus(403);
    }

    public function test_admin_puede_crear_un_club(): void
    {
        $admin = User::factory()->admin()->create();

        $this->json('POST', '/api/v1/clubes', [
            'nombre' => 'Club Nuevo',
            'tipo' => 'conquistadores',
        ], $this->headersFor($admin))
            ->assertResponseStatus(201);
    }

    public function test_padre_no_puede_listar_usuarios(): void
    {
        $padre = User::factory()->padre()->create();

        $this->json('GET', '/api/v1/usuarios', [], $this->headersFor($padre))
            ->assertResponseStatus(403);
    }

    public function test_admin_puede_listar_usuarios(): void
    {
        $admin = User::factory()->admin()->create();

        $this->json('GET', '/api/v1/usuarios', [], $this->headersFor($admin))
            ->assertResponseStatus(200);
    }
}
