<?php

namespace App\Policies;

use App\Enums\Rol;
use App\Models\Poa;
use App\Models\User;

/**
 * Política del POA con alcance por club.
 * ADMIN (general) tiene acceso total; el resto solo ve/gestiona su club.
 */
class PoaPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Poa $poa): bool
    {
        return $this->mismoClub($user, $poa);
    }

    public function create(User $user): bool
    {
        return in_array($user->rol, [Rol::ADMIN, Rol::DIRECTOR], true);
    }

    public function update(User $user, Poa $poa): bool
    {
        return $this->puedeGestionar($user, $poa);
    }

    public function delete(User $user, Poa $poa): bool
    {
        return $this->puedeGestionar($user, $poa);
    }

    private function puedeGestionar(User $user, Poa $poa): bool
    {
        if ($user->rol === Rol::ADMIN) {
            return true;
        }

        if ($user->rol !== Rol::DIRECTOR) {
            return false;
        }

        return $user->club_id === $poa->club_id;
    }

    private function mismoClub(User $user, Poa $poa): bool
    {
        if ($user->rol === Rol::ADMIN) {
            return true;
        }

        return $user->club_id === $poa->club_id;
    }
}
