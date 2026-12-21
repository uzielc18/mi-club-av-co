<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Unidad extends Model
{
    use HasFactory, HasUuids;

    /**
     * Máximo de integrantes activos por unidad (regla de negocio).
     */
    public const MAX_INTEGRANTES = 12;

    protected $table = 'unidades';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'clase_id',
        'nombre',
        'tipo',
        'activo',
        'created_by',
    ];

    protected $casts = [
        'activo' => 'boolean',
    ];

    public function clase(): BelongsTo
    {
        return $this->belongsTo(Clase::class);
    }

    public function consejeros(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'consejeros', 'unidad_id', 'usuario_id')->withTimestamps();
    }

    public function integrantes(): HasMany
    {
        return $this->hasMany(Integrante::class);
    }

    public function integrantesActivos(): HasMany
    {
        return $this->integrantes()->where('activo', true);
    }
}
