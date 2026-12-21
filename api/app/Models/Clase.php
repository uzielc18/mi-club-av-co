<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Clase extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'clases';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'club_id',
        'nombre',
        'edad_min',
        'edad_max',
        'instructor_id',
        'activo',
    ];

    protected $casts = [
        'edad_min' => 'integer',
        'edad_max' => 'integer',
        'activo' => 'boolean',
    ];

    public function club(): BelongsTo
    {
        return $this->belongsTo(Club::class);
    }

    public function instructor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'instructor_id');
    }

    public function unidades(): HasMany
    {
        return $this->hasMany(Unidad::class);
    }
}
