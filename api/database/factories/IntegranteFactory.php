<?php

namespace Database\Factories;

use App\Enums\Genero;
use App\Models\Integrante;
use App\Models\Unidad;
use Illuminate\Database\Eloquent\Factories\Factory;

class IntegranteFactory extends Factory
{
    protected $model = Integrante::class;

    public function definition(): array
    {
        return [
            'unidad_id' => Unidad::factory(),
            'nombre' => $this->faker->firstName(),
            'apellido' => $this->faker->lastName(),
            'fecha_nacimiento' => $this->faker->dateTimeBetween('-15 years', '-6 years')->format('Y-m-d'),
            'genero' => $this->faker->randomElement(Genero::all()),
            'activo' => true,
        ];
    }
}
