<?php

namespace Tests;

use App\Models\Clase;
use App\Models\Club;
use App\Models\User;
use Laravel\Lumen\Testing\DatabaseMigrations;

class UnidadConsejerosTest extends TestCase
{
    use DatabaseMigrations;

    private function crearClase(): Clase
    {
        $club = Club::factory()->create();

        return Clase::factory()->create(['club_id' => $club->id]);
    }

    public function test_unidad_se_crea_con_exactamente_2_consejeros(): void
    {
        $clase = $this->crearClase();
        $c1 = User::factory()->consejero()->create();
        $c2 = User::factory()->consejero()->create();

        $response = $this->json('POST', '/api/v1/unidades', [
            'claseId' => $clase->id,
            'nombre' => 'Hombres',
            'tipo' => 'H',
            'consejeroIds' => [$c1->id, $c2->id],
        ], $this->headersFor(User::factory()->admin()->create()));
        $response->assertResponseStatus(201);
        $response->seeJsonStructure(['data' => ['consejeros']]);
    }

    public function test_unidad_con_un_solo_consejero_es_rechazada(): void
    {
        $clase = $this->crearClase();
        $c1 = User::factory()->consejero()->create();

        $this->json('POST', '/api/v1/unidades', [
            'claseId' => $clase->id,
            'nombre' => 'Hombres',
            'tipo' => 'H',
            'consejeroIds' => [$c1->id],
        ], $this->headersFor(User::factory()->admin()->create()))
            ->assertResponseStatus(422);
    }

    public function test_consejero_debe_tener_rol_consejero(): void
    {
        $clase = $this->crearClase();
        $padre1 = User::factory()->padre()->create();
        $padre2 = User::factory()->padre()->create();

        $this->json('POST', '/api/v1/unidades', [
            'claseId' => $clase->id,
            'nombre' => 'Hombres',
            'tipo' => 'H',
            'consejeroIds' => [$padre1->id, $padre2->id],
        ], $this->headersFor(User::factory()->admin()->create()))
            ->assertResponseStatus(422);
    }
}
