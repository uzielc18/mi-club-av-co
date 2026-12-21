<?php

namespace App\Http\Resources;

use App\Models\User;

class UserResource extends Resource
{
    public function __construct(private readonly User $user)
    {
    }

    public function toArray(): array
    {
        return [
            'id' => $this->user->id,
            'nombre' => $this->user->nombre,
            'apellido' => $this->user->apellido,
            'email' => $this->user->email,
            'rol' => $this->user->rol,
            'clubId' => $this->user->club_id,
            'telefono' => $this->user->telefono,
            'activo' => $this->user->activo,
            'createdAt' => $this->user->created_at?->toISOString(),
            'updatedAt' => $this->user->updated_at?->toISOString(),
        ];
    }
}
