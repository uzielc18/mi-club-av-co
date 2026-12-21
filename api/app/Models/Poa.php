<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Poa extends Model
{
    use HasUuids;

    protected $table = 'poas';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'club_id',
        'anio',
        'objetivo',
        'meta_participantes',
        'meta_miembros',
        'meta_estudiantes_biblia',
        'meta_bautismos',
        'estado',
    ];

    protected $casts = [
        'anio' => 'integer',
        'meta_participantes' => 'integer',
        'meta_miembros' => 'integer',
        'meta_estudiantes_biblia' => 'integer',
        'meta_bautismos' => 'integer',
    ];

    public function club(): BelongsTo
    {
        return $this->belongsTo(Club::class);
    }

    public function actividades(): HasMany
    {
        return $this->hasMany(PoaActividad::class)->orderBy('dia_inicio');
    }

    public function directiva(): HasMany
    {
        return $this->hasMany(PoaDirectiva::class);
    }
}
