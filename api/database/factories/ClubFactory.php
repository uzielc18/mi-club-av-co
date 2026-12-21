<?php

namespace Database\Factories;

use App\Enums\ClubTipo;
use App\Models\Club;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

class ClubFactory extends Factory
{
    protected $model = Club::class;

    public function definition(): array
    {
        $nombre = $this->faker->unique()->company();

        return [
            'nombre' => $nombre,
            'tipo' => $this->faker->randomElement(ClubTipo::all()),
            'slug' => Str::slug($nombre),
            'activo' => true,
        ];
    }

    public function conquistadores(): static
    {
        return $this->state(fn () => ['tipo' => ClubTipo::CONQUISTADORES]);
    }

    public function aventureros(): static
    {
        return $this->state(fn () => ['tipo' => ClubTipo::AVENTUREROS]);
    }
}
