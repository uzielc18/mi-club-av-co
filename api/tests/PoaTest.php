<?php

namespace Tests;

use App\Models\Clase;
use App\Models\Club;
use App\Models\Especialidad;
use App\Models\User;
use Laravel\Lumen\Testing\DatabaseMigrations;

class PoaTest extends TestCase
{
    use DatabaseMigrations;

    private function directorDe(Club $club): User
    {
        return User::factory()->create(['rol' => 'DIRECTOR', 'club_id' => $club->id]);
    }

    private function especialidad(): Especialidad
    {
        return Especialidad::firstOrCreate(
            ['codigo' => 'AM 001'],
            ['nombre' => 'Cometas', 'area' => 'AM', 'activo' => true]
        );
    }

    private function crearPoa(User $director): string
    {
        $this->json('POST', '/api/v1/poas', ['anio' => 2026, 'objetivo' => 'Objetivo'], $this->headersFor($director))
            ->assertResponseStatus(201);

        return json_decode($this->response->getContent(), true)['data']['id'];
    }

    public function test_director_puede_crear_poa_de_su_club(): void
    {
        $club = Club::factory()->create();
        $director = $this->directorDe($club);

        $this->json('POST', '/api/v1/poas', [
            'anio' => 2026,
            'objetivo' => 'Objetivo de prueba',
        ], $this->headersFor($director))
            ->assertResponseStatus(201);
    }

    public function test_director_no_accede_a_poa_de_otro_club(): void
    {
        $clubA = Club::factory()->create();
        $clubB = Club::factory()->create();
        $directorA = $this->directorDe($clubA);
        $directorB = $this->directorDe($clubB);

        $poaId = $this->crearPoa($directorA);

        $this->json('GET', "/api/v1/poas/$poaId", [], $this->headersFor($directorB))
            ->assertResponseStatus(403);
    }

    public function test_director_agrega_actividad_al_poa(): void
    {
        $club = Club::factory()->create();
        $director = $this->directorDe($club);

        $poaId = $this->crearPoa($director);

        $this->json('POST', "/api/v1/poas/$poaId/actividades", [
            'mes' => 'enero',
            'diaInicio' => 19,
            'nombre' => 'Capacitación de Consejeros',
            'responsableClave' => 'directiva',
            'presupuestoEstimado' => 150,
        ], $this->headersFor($director))
            ->assertResponseStatus(201);
    }

    public function test_instructor_llena_especialidad_de_su_clase(): void
    {
        $club = Club::factory()->create();
        $director = $this->directorDe($club);
        $instructor = User::factory()->create(['rol' => 'INSTRUCTOR', 'club_id' => $club->id]);
        $clase = Clase::factory()->create(['club_id' => $club->id, 'instructor_id' => $instructor->id]);

        $poaId = $this->crearPoa($director);
        $this->json('POST', "/api/v1/poas/$poaId/actividades", [
            'mes' => 'febrero', 'tipo' => 'regular', 'diaInicio' => 14, 'nombre' => 'Actividades regulares',
        ], $this->headersFor($director));
        $actividadId = json_decode($this->response->getContent(), true)['data']['id'];

        // segundo domingo disponible para la 2ª sesión
        $this->json('POST', "/api/v1/poas/$poaId/actividades", [
            'mes' => 'febrero', 'tipo' => 'regular', 'diaInicio' => 21, 'nombre' => 'Actividades regulares',
        ], $this->headersFor($director));

        $this->json('PUT', "/api/v1/actividades/$actividadId/detalle", [
            'claseId' => $clase->id,
            'especialidadId' => $this->especialidad()->id,
            'numSesiones' => 2,
        ], $this->headersFor($instructor))
            ->assertResponseStatus(200);
    }

    public function test_instructor_no_llena_especialidad_de_otra_clase(): void
    {
        $club = Club::factory()->create();
        $director = $this->directorDe($club);
        $instructorA = User::factory()->create(['rol' => 'INSTRUCTOR', 'club_id' => $club->id]);
        $instructorB = User::factory()->create(['rol' => 'INSTRUCTOR', 'club_id' => $club->id]);
        $claseA = Clase::factory()->create(['club_id' => $club->id, 'instructor_id' => $instructorA->id]);
        $claseB = Clase::factory()->create(['club_id' => $club->id, 'instructor_id' => $instructorB->id]);

        $poaId = $this->crearPoa($director);
        $this->json('POST', "/api/v1/poas/$poaId/actividades", [
            'mes' => 'febrero', 'tipo' => 'regular', 'diaInicio' => 14, 'nombre' => 'Actividades regulares',
        ], $this->headersFor($director));
        $actividadId = json_decode($this->response->getContent(), true)['data']['id'];

        $this->json('POST', "/api/v1/poas/$poaId/actividades", [
            'mes' => 'febrero', 'tipo' => 'regular', 'diaInicio' => 21, 'nombre' => 'Actividades regulares',
        ], $this->headersFor($director));

        // instructorA intenta llenar la especialidad de la clase de instructorB
        $this->json('PUT', "/api/v1/actividades/$actividadId/detalle", [
            'claseId' => $claseB->id,
            'especialidadId' => $this->especialidad()->id,
            'numSesiones' => 1,
        ], $this->headersFor($instructorA))
            ->assertResponseStatus(403);

        // y sí puede la suya
        $this->json('PUT', "/api/v1/actividades/$actividadId/detalle", [
            'claseId' => $claseA->id,
            'especialidadId' => $this->especialidad()->id,
            'numSesiones' => 2,
        ], $this->headersFor($instructorA))
            ->assertResponseStatus(200);
    }

    public function test_instructor_no_puede_reusar_un_domingo_ya_asignado(): void
    {
        $club = Club::factory()->create();
        $director = $this->directorDe($club);
        $instructor = User::factory()->create(['rol' => 'INSTRUCTOR', 'club_id' => $club->id]);
        $clase = Clase::factory()->create(['club_id' => $club->id, 'instructor_id' => $instructor->id]);

        $poaId = $this->crearPoa($director);
        $ids = [];
        foreach ([[14], [21], [28]] as $dia) {
            $this->json('POST', "/api/v1/poas/$poaId/actividades", [
                'mes' => 'febrero', 'tipo' => 'regular', 'diaInicio' => $dia[0], 'nombre' => 'Actividades regulares',
            ], $this->headersFor($director));
            $ids[] = json_decode($this->response->getContent(), true)['data']['id'];
        }

        // especialidad A consume los domingos [0] y [1]
        $this->json('PUT', "/api/v1/actividades/$ids[0]/detalle", [
            'claseId' => $clase->id,
            'especialidadId' => $this->especialidad()->id,
            'numSesiones' => 2,
        ], $this->headersFor($instructor))
            ->assertResponseStatus(200);

        // el domingo [1] ya está consumido → conflicto
        $this->json('PUT', "/api/v1/actividades/$ids[1]/detalle", [
            'claseId' => $clase->id,
            'especialidadId' => $this->especialidad()->id,
            'numSesiones' => 1,
        ], $this->headersFor($instructor))
            ->assertResponseStatus(422);
    }
}
