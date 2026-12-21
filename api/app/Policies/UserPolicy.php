<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\User;

/**
 * La gestión de usuarios es exclusiva del rol ADMIN (directiva).
 */
class UserPolicy
{
    public function viewAny(User $user): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true);
    }

    public function view(User $user, User $model): bool
    {
        if ($user->rol === Rol::ADMIN) {
            return true;
        }

        if ($user->rol === Rol::DIRECTOR) {
            return $user->club_id === $model->club_id;
        }

        return false;
    }

    public function create(User $user): bool
    {
        return $user->rol === Rol::ADMIN;
    }

    public function update(User $user, User $model): bool
    {
        return $user->rol === Rol::ADMIN;
    }

    public function delete(User $user, User $model): bool
    {
        return $user->rol === Rol::ADMIN;
    }
}
