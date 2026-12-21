<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Str;

class Club extends Model
{
    use HasFactory, HasUuids;

    protected $table = 'clubes';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'nombre',
        'tipo',
        'slug',
        'activo',
    ];

    protected $casts = [
        'activo' => 'boolean',
    ];

    protected static function booted(): void
    {
        static::creating(function (Club $club) {
            if (empty($club->slug)) {
                $club->slug = Str::slug($club->nombre);
            }
        });
    }

    public function clases(): HasMany
    {
        return $this->hasMany(Clase::class);
    }
}
