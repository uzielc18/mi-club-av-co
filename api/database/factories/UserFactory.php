<?php

namespace Database\Factories;

use App\Enums\Rol;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;

class UserFactory extends Factory
{
    protected $model = User::class;

    public function definition(): array
    {
        return [
            'nombre' => $this->faker->firstName(),
            'apellido' => $this->faker->lastName(),
            'email' => $this->faker->unique()->safeEmail(),
            'password' => Hash::make('password'),
            'rol' => Rol::PADRE,
            'telefono' => $this->faker->phoneNumber(),
            'activo' => true,
        ];
    }

    public function admin(): static
    {
        return $this->state(fn () => ['rol' => Rol::ADMIN]);
    }

    public function instructor(): static
    {
        return $this->state(fn () => ['rol' => Rol::INSTRUCTOR]);
    }

    public function consejero(): static
    {
        return $this->state(fn () => ['rol' => Rol::CONSEJERO]);
    }

    public function padre(): static
    {
        return $this->state(fn () => ['rol' => Rol::PADRE]);
    }
}
