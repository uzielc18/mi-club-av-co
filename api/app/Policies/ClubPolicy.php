<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\Club;
use App\Models\User;

class ClubPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Club $club): bool
    {
        return true;
    }

    public function create(User $user): bool
    {
        return $user->rol === Rol::ADMIN;
    }

    public function update(User $user, Club $club): bool
    {
        return $user->rol === Rol::ADMIN;
    }

    public function delete(User $user, Club $club): bool
    {
        return $user->rol === Rol::ADMIN;
    }
}
