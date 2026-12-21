<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Especialidad extends Model
{
    use HasUuids;

    protected $table = 'especialidades';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = ['codigo', 'nombre', 'area', 'clase_id', 'requisitos', 'logotipo', 'activo'];

    protected $casts = [
        'activo' => 'boolean',
    ];

    public function clase(): BelongsTo
    {
        return $this->belongsTo(Clase::class);
    }
}
