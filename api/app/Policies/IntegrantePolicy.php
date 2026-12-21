<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\Integrante;
use App\Models\User;

class IntegrantePolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Integrante $integrante): bool
    {
        return true;
    }

    public function create(User $user): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR, Rol::INSTRUCTOR, Rol::CONSEJERO], true);
    }

    public function update(User $user, Integrante $integrante): bool
    {
        return $this->puedeGestionar($user, $integrante);
    }

    public function delete(User $user, Integrante $integrante): bool
    {
        return $this->puedeGestionar($user, $integrante);
    }

    private function puedeGestionar(User $user, Integrante $integrante): bool
    {
        if ($user->rol === Rol::DIRECTOR) {
            return $user->club_id === $integrante->unidad->clase->club_id;
        }

        // INSTRUCTOR / CONSEJERO: solo su clase/unidad Y solo lo que ellos ingresaron.
        if ($integrante->created_by !== $user->id) {
            return false;
        }

        $unidad = $integrante->unidad;

        if ($user->rol === Rol::INSTRUCTOR) {
            return $unidad->clase->instructor_id === $user->id;
        }

        if ($user->rol === Rol::CONSEJERO) {
            return $unidad->consejeros()->where('usuario_id', $user->id)->exists();
        }

        return false;
    }
}
