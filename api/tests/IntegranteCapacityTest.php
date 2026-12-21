<?php

namespace Tests;

use App\Models\Clase;
use App\Models\Club;
use App\Models\Integrante;
use App\Models\Unidad;
use App\Models\User;
use Laravel\Lumen\Testing\DatabaseMigrations;

class IntegranteCapacityTest extends TestCase
{
    use DatabaseMigrations;

    private function crearUnidad(): Unidad
    {
        $club = Club::factory()->create();
        $clase = Clase::factory()->create(['club_id' => $club->id]);

        $unidad = Unidad::factory()->create(['clase_id' => $clase->id]);
        $c1 = User::factory()->consejero()->create();
        $c2 = User::factory()->consejero()->create();
        $unidad->consejeros()->sync([$c1->id, $c2->id]);

        return $unidad;
    }

    private function payload(Unidad $unidad): array
    {
        return [
            'unidadId' => $unidad->id,
            'nombre' => 'Pedro',
            'apellido' => 'López',
            'fechaNacimiento' => '2015-05-05',
            'genero' => 'M',
        ];
    }

    public function test_no_se_supera_el_maximo_de_12_integrantes_activos(): void
    {
        $unidad = $this->crearUnidad();
        Integrante::factory()->count(12)->create(['unidad_id' => $unidad->id, 'activo' => true]);

        $this->json('POST', '/api/v1/integrantes', $this->payload($unidad), $this->headersFor(User::factory()->admin()->create()))
            ->assertResponseStatus(422);
    }

    public function test_se_puede_agregar_el_integrante_numero_12(): void
    {
        $unidad = $this->crearUnidad();
        Integrante::factory()->count(11)->create(['unidad_id' => $unidad->id, 'activo' => true]);

        $this->json('POST', '/api/v1/integrantes', $this->payload($unidad), $this->headersFor(User::factory()->admin()->create()))
            ->assertResponseStatus(201);
    }

    public function test_integrante_inactivo_no_cuenta_para_el_limite(): void
    {
        $unidad = $this->crearUnidad();
        Integrante::factory()->count(12)->create(['unidad_id' => $unidad->id, 'activo' => true]);

        // Se desactiva uno: quedan 11 activos, por lo que se puede agregar otro.
        Integrante::where('unidad_id', $unidad->id)->first()->update(['activo' => false]);

        $this->json('POST', '/api/v1/integrantes', $this->payload($unidad), $this->headersFor(User::factory()->admin()->create()))
            ->assertResponseStatus(201);
    }
}
