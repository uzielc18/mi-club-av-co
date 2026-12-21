<?php

namespace Database\Seeders;

use App\Enums\ClubTipo;
use App\Enums\EspecialidadArea;
use App\Enums\Genero;
use App\Enums\Rol;
use App\Enums\UnidadTipo;
use App\Models\Clase;
use App\Models\Club;
use App\Models\Especialidad;
use App\Models\Integrante;
use App\Models\Poa;
use App\Models\Unidad;
use App\Models\User;
use Carbon\Carbon;
use Faker\Generator;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class DatabaseSeeder extends Seeder
{
    private Generator $faker;

    public function run(): void
    {
        $this->faker = app(Generator::class);

        $admin = $this->crearUsuario('Admin', 'General', 'admin@rigel.org', Rol::ADMIN);

        $conquistadores = $this->crearClub('Club de Conquistadores Rigel', ClubTipo::CONQUISTADORES);
        $aventureros = $this->crearClub('Club de Aventureros Rigel', ClubTipo::AVENTUREROS);

        // Directiva (admin de club) por club
        $this->crearUsuario('Directora', 'Aventureros', 'director-aventureros@rigel.org', Rol::DIRECTOR, $aventureros->id);
        $this->crearUsuario('Director', 'Conquistadores', 'director-conquistadores@rigel.org', Rol::DIRECTOR, $conquistadores->id);

        $clasesConquistadores = [
            'Amigo' => 10,
            'Compañero' => 11,
            'Explorador' => 12,
            'Pionero' => 13,
            'Excursionista' => 14,
            'Guía' => 15,
        ];

        $clasesAventureros = [
            'Abejitas' => 6,
            'Rayitos' => 7,
            'Constructores' => 8,
            'Manos Ayudadoras' => 9,
        ];

        foreach ($clasesConquistadores as $nombre => $edad) {
            $this->crearClaseCompleta($conquistadores, $nombre, $edad, 8);
        }

        foreach ($clasesAventureros as $nombre => $edad) {
            $this->crearClaseCompleta($aventureros, $nombre, $edad, 1);
        }

        $this->seedEspecialidades();

        $this->seedPoa2026($aventureros);

        $this->command->info('Seeder completado: '.$admin->email.' / password');
    }

    private function crearUsuario(string $nombre, string $apellido, string $email, string $rol, ?string $clubId = null): User
    {
        return User::create([
            'nombre' => $nombre,
            'apellido' => $apellido,
            'email' => $email,
            'password' => Hash::make('password'),
            'rol' => $rol,
            'club_id' => $clubId,
            'telefono' => $this->faker->phoneNumber(),
            'activo' => true,
        ]);
    }

    private function crearClub(string $nombre, string $tipo): Club
    {
        return Club::create([
            'nombre' => $nombre,
            'tipo' => $tipo,
            'slug' => Str::slug($nombre),
            'activo' => true,
        ]);
    }

    private function crearClaseCompleta(Club $club, string $nombre, int $edad, int $integrantesPorUnidad): void
    {
        $slug = Str::slug($nombre);

        $instructor = $this->crearUsuario(
            'Instructor',
            $slug,
            'instructor-'.$slug.'@rigel.org',
            Rol::INSTRUCTOR,
            $club->id
        );

        $clase = Clase::create([
            'club_id' => $club->id,
            'nombre' => $nombre,
            'edad_min' => $edad,
            'edad_max' => $edad,
            'instructor_id' => $instructor->id,
            'activo' => true,
        ]);

        $this->crearUnidadCompleta($clase, 'Hombres', UnidadTipo::HOMBRES, Genero::MASCULINO, $integrantesPorUnidad);
        $this->crearUnidadCompleta($clase, 'Mujeres', UnidadTipo::MUJERES, Genero::FEMENINO, $integrantesPorUnidad);
    }

    private function crearUnidadCompleta(Clase $clase, string $nombre, string $tipo, string $genero, int $integrantes): void
    {
        $slugClase = Str::slug($clase->nombre);
        $slugUnidad = Str::slug($nombre);

        $consejero1 = $this->crearUsuario(
            'Consejero',
            $slugClase.'-'.$slugUnidad.'-1',
            'consejero-'.$slugClase.'-'.$slugUnidad.'-1@rigel.org',
            Rol::CONSEJERO,
            $clase->club_id
        );
        $consejero2 = $this->crearUsuario(
            'Consejero',
            $slugClase.'-'.$slugUnidad.'-2',
            'consejero-'.$slugClase.'-'.$slugUnidad.'-2@rigel.org',
            Rol::CONSEJERO,
            $clase->club_id
        );

        $unidad = Unidad::create([
            'clase_id' => $clase->id,
            'nombre' => $clase->nombre.' '.$nombre,
            'tipo' => $tipo,
            'activo' => true,
        ]);

        $unidad->consejeros()->sync([$consejero1->id, $consejero2->id]);

        for ($i = 0; $i < $integrantes; $i++) {
            Integrante::create([
                'unidad_id' => $unidad->id,
                'nombre' => $this->faker->firstName($genero === Genero::FEMENINO ? 'female' : 'male'),
                'apellido' => $this->faker->lastName(),
                'fecha_nacimiento' => Carbon::now()->subYears($clase->edad_min)->format('Y-m-d'),
                'genero' => $genero,
                'activo' => true,
            ]);
        }
    }

    private function seedEspecialidades(): void
    {
        $requisitos = json_decode(
            (string) file_get_contents(__DIR__.'/data/especialidades_requisitos.json'),
            true
        ) ?: [];

        $lista = [
            // Artes y Manualidades
            ['AM 001', 'Cometas', EspecialidadArea::AM],
            ['AM 002', 'Artes', EspecialidadArea::AM],
            ['AM 003', 'Música', EspecialidadArea::AM],
            ['AM 004', 'Artista', EspecialidadArea::AM],
            ['AM 005', 'Cestería', EspecialidadArea::AM],
            ['AM 006', 'Manualidades', EspecialidadArea::AM],
            ['AM 007', 'Crítico de los medios de comunicación', EspecialidadArea::AM],
            // Habilidades Domésticas
            ['HD 001', 'Arte Culinario', EspecialidadArea::HD],
            ['HD 002', 'Cortesía', EspecialidadArea::HD],
            ['HD 003', 'Jardinería', EspecialidadArea::HD],
            ['HD 004', 'Manualidades Hogareñas', EspecialidadArea::HD],
            ['HD 005', 'Colaboración en el Hogar', EspecialidadArea::HD],
            ['HD 006', 'Higiene', EspecialidadArea::HD],
            ['HD 007', 'Costura y Diversión', EspecialidadArea::HD],
            // Estudio de la Naturaleza
            ['EN 001', 'Flores', EspecialidadArea::EN],
            ['EN 002', 'Amigo de la naturaleza', EspecialidadArea::EN],
            ['EN 003', 'Geología', EspecialidadArea::EN],
            ['EN 004', 'Amigo de las aves', EspecialidadArea::EN],
            ['EN 005', 'Amigo de los animales', EspecialidadArea::EN],
            ['EN 006', 'Árboles', EspecialidadArea::EN],
            ['EN 007', 'Ecología', EspecialidadArea::EN],
            // Actividades Recreativas
            ['AR 001', 'Amigo gentil', EspecialidadArea::AR],
            ['AR 002', 'Coleccionista', EspecialidadArea::AR],
            ['AR 003', 'Astronomía', EspecialidadArea::AR],
            ['AR 004', 'Carpintería', EspecialidadArea::AR],
            ['AR 005', 'Guía', EspecialidadArea::AR],
            ['AR 006', 'Seguridad en las carreteras', EspecialidadArea::AR],
            ['AR 007', 'Seguridad', EspecialidadArea::AR],
            ['AR 008', 'Patinaje', EspecialidadArea::AR],
            ['AR 009', 'Observación', EspecialidadArea::AR],
            ['AR 010', 'Natación I', EspecialidadArea::AR],
            ['AR 011', 'Natación II', EspecialidadArea::AR],
            ['AR 012', 'Lenguaje de señas', EspecialidadArea::AR],
            ['AR 013', 'Acampante', EspecialidadArea::AR],
            ['AR 014', 'Periodista', EspecialidadArea::AR],
            ['AR 015', 'Computación', EspecialidadArea::AR],
            ['AR 016', 'Ciclista', EspecialidadArea::AR],
            ['AR 017', 'Primeros auxilios', EspecialidadArea::AR],
            ['AR 018', 'Aptitud física', EspecialidadArea::AR],
            ['AR 019', 'Gimnasta', EspecialidadArea::AR],
            ['AR 020', 'Cuidado de la salud', EspecialidadArea::AR],
            ['AR 021', 'Excelencia en la lectura', EspecialidadArea::AR],
            ['AR 022', 'Olimpiadas', EspecialidadArea::AR],
            ['AR 023', 'Caminata', EspecialidadArea::AR],
            // Actividades Espirituales
            ['AE 001', 'Amigo de Jesús', EspecialidadArea::AE],
            ['AE 002', 'Biblia I', EspecialidadArea::AE],
            ['AE 003', 'Biblia II', EspecialidadArea::AE],
            ['AE 004', 'Temperancia', EspecialidadArea::AE],
            ['AE 005', 'Mayordomo sabio', EspecialidadArea::AE],
            ['AE 006', 'Promesas bíblicas', EspecialidadArea::AE],
            ['AE 007', 'Pioneros de la iglesia I', EspecialidadArea::AE],
            ['AE 008', 'Pioneros de la iglesia II', EspecialidadArea::AE],
            ['AE 009', 'Regreso de Jesús', EspecialidadArea::AE],
        ];

        foreach ($lista as [$codigo, $nombre, $area]) {
            Especialidad::updateOrCreate(
                ['codigo' => $codigo],
                [
                    'nombre' => $nombre,
                    'area' => $area,
                    'requisitos' => implode("\n", $requisitos[$codigo] ?? []),
                    'activo' => true,
                ]
            );
        }
    }

    /** POA de ejemplo 2026 (Club de Aventureros Rigel), tomado del Excel oficial. */
    private function seedPoa2026(Club $club): void
    {
        $data = json_decode((string) file_get_contents(__DIR__.'/data/poa_2026.json'), true) ?: [];
        $header = $data['header'] ?? [];
        $actividades = $data['actividades'] ?? [];

        $cargoEmails = [
            'directora' => 'wuagner-arica@rigel.org',
            'asociada' => 'magaly-garcia@rigel.org',
            'secretaria' => 'flor-sulca@rigel.org',
            'tesorera' => 'cristian-flores@rigel.org',
        ];

        $directiva = [];
        foreach ($header['directiva'] ?? [] as $item) {
            $nombre = trim($item['nombre'] ?? '');
            $partes = preg_split('/\s+/', $nombre, 2);
            $n = $partes[0] ?? ucfirst($item['cargo']);
            $a = $partes[1] ?? '';

            $usuario = User::firstOrCreate(
                ['email' => $cargoEmails[$item['cargo']] ?? ($item['cargo'].'-rigel@rigel.org')],
                [
                    'nombre' => $n,
                    'apellido' => $a,
                    'password' => Hash::make('password'),
                    'rol' => Rol::DIRECTOR,
                    'club_id' => $club->id,
                    'activo' => true,
                ]
            );

            $directiva[] = ['cargo' => $item['cargo'], 'usuarioId' => $usuario->id];
        }

        $poa = Poa::create([
            'club_id' => $club->id,
            'anio' => 2026,
            'objetivo' => $header['objetivo'] ?? null,
            'meta_participantes' => (int) ($header['metaParticipantes'] ?? 0),
            'meta_miembros' => (int) ($header['metaMiembros'] ?? 0),
            'meta_estudiantes_biblia' => (int) ($header['metaEstudiantesBiblia'] ?? 0),
            'meta_bautismos' => (int) ($header['metaBautismos'] ?? 0),
            'estado' => 'borrador',
        ]);

        foreach ($directiva as $item) {
            $poa->directiva()->create(['cargo' => $item['cargo'], 'usuario_id' => $item['usuarioId']]);
        }

        foreach ($actividades as $a) {
            $poa->actividades()->create([
                'tipo' => $a['tipo'],
                'mes' => $a['mes'],
                'dia_inicio' => (int) ($a['diaInicio'] ?? 1),
                'dia_fin' => isset($a['diaFin']) ? (int) $a['diaFin'] : null,
                'nombre' => $a['nombre'],
                'responsable_clave' => $a['responsableClave'] ?? 'general',
                'detalle' => ($a['detalle'] ?? '') !== '' ? $a['detalle'] : null,
                'presupuesto_estimado' => (float) ($a['presupuesto'] ?? 0),
            ]);
        }
    }
}
