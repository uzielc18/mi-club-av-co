<?php

namespace App\Models;

use App\Enums\Rol;
use Illuminate\Auth\Authenticatable;
use Illuminate\Contracts\Auth\Access\Authorizable as AuthorizableContract;
use Illuminate\Contracts\Auth\Authenticatable as AuthenticatableContract;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Laravel\Lumen\Auth\Authorizable;

class User extends Model implements AuthenticatableContract, AuthorizableContract
{
    use Authenticatable, Authorizable, HasFactory, HasUuids;

    protected $table = 'usuarios';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'nombre',
        'apellido',
        'email',
        'password',
        'rol',
        'club_id',
        'telefono',
        'activo',
    ];

    protected $hidden = ['password'];

    protected $casts = [
        'activo' => 'boolean',
    ];

    public function esAdmin(): bool
    {
        return $this->rol === Rol::ADMIN;
    }

    public function club(): BelongsTo
    {
        return $this->belongsTo(Club::class);
    }

    /**
     * ¿Puede este usuario gestionar (ver/llenar) el detalle de una clase?
     * ADMIN: todas · DIRECTOR: su club · INSTRUCTOR: su clase · CONSEJERO: la clase de su unidad.
     */
    public function puedeGestionarClase(Clase $clase): bool
    {
        if ($this->rol === Rol::ADMIN) {
            return true;
        }

        if ($this->rol === Rol::DIRECTOR) {
            return $this->club_id === $clase->club_id;
        }

        if ($this->rol === Rol::INSTRUCTOR) {
            return $clase->instructor_id === $this->id;
        }

        if ($this->rol === Rol::CONSEJERO) {
            return $clase->unidades()
                ->whereHas('consejeros', fn ($q) => $q->where('usuario_id', $this->id))
                ->exists();
        }

        return false;
    }

    public function clasesComoInstructor(): HasMany
    {
        return $this->hasMany(Clase::class, 'instructor_id');
    }

    public function unidades(): BelongsToMany
    {
        return $this->belongsToMany(Unidad::class, 'consejeros', 'usuario_id', 'unidad_id')->withTimestamps();
    }
}
