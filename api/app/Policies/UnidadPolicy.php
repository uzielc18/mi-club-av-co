<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\Unidad;
use App\Models\User;

class UnidadPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Unidad $unidad): bool
    {
        return true;
    }

    public function create(User $user): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR, Rol::INSTRUCTOR, Rol::CONSEJERO], true);
    }

    public function update(User $user, Unidad $unidad): bool
    {
        return $this->puedeGestionar($user, $unidad);
    }

    public function delete(User $user, Unidad $unidad): bool
    {
        return $this->puedeGestionar($user, $unidad);
    }

    private function puedeGestionar(User $user, Unidad $unidad): bool
    {
        if ($user->rol === Rol::DIRECTOR) {
            return $user->club_id === $unidad->clase->club_id;
        }

        // INSTRUCTOR / CONSEJERO: solo su clase/unidad Y solo lo que ellos ingresaron.
        if ($unidad->created_by !== $user->id) {
            return false;
        }

        if ($user->rol === Rol::INSTRUCTOR) {
            return $unidad->clase->instructor_id === $user->id;
        }

        if ($user->rol === Rol::CONSEJERO) {
            return $unidad->consejeros()->where('usuario_id', $user->id)->exists();
        }

        return false;
    }
}
