<?php

namespace Database\Factories;

use App\Models\Clase;
use App\Models\Club;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

class ClaseFactory extends Factory
{
    protected $model = Clase::class;

    public function definition(): array
    {
        $edadMin = $this->faker->numberBetween(6, 15);

        return [
            'club_id' => Club::factory(),
            'nombre' => $this->faker->unique()->word(),
            'edad_min' => $edadMin,
            'edad_max' => $edadMin,
            'instructor_id' => User::factory()->instructor(),
            'activo' => true,
        ];
    }
}
