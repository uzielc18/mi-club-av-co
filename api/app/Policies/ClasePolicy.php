<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\Clase;
use App\Models\User;

class ClasePolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Clase $clase): bool
    {
        return true;
    }

    public function create(User $user): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true);
    }

    public function update(User $user, Clase $clase): bool
    {
        if ($user->rol === Rol::DIRECTOR) {
            return $user->club_id === $clase->club_id;
        }

        if ($user->rol === Rol::INSTRUCTOR) {
            return $clase->instructor_id === $user->id;
        }

        return false;
    }

    public function delete(User $user, Clase $clase): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true);
    }
}
