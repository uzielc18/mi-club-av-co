<?php

namespace Database\Factories;

use App\Enums\UnidadTipo;
use App\Models\Clase;
use App\Models\Unidad;
use Illuminate\Database\Eloquent\Factories\Factory;

class UnidadFactory extends Factory
{
    protected $model = Unidad::class;

    public function definition(): array
    {
        return [
            'clase_id' => Clase::factory(),
            'nombre' => $this->faker->unique()->word(),
            'tipo' => $this->faker->randomElement(UnidadTipo::all()),
            'activo' => true,
        ];
    }
}
