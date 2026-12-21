<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Integrante extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'integrantes';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'unidad_id',
        'nombre',
        'apellido',
        'fecha_nacimiento',
        'genero',
        'activo',
        'created_by',
    ];

    protected $casts = [
        'fecha_nacimiento' => 'date',
        'activo' => 'boolean',
    ];

    public function unidad(): BelongsTo
    {
        return $this->belongsTo(Unidad::class);
    }
}
