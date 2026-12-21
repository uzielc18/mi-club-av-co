<?php

namespace App\Models;

use App\Enums\Mes;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

class PoaActividad extends Model
{
    use HasUuids;

    protected $table = 'poa_actividades';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = [
        'poa_id',
        'tipo',
        'mes',
        'dia_inicio',
        'dia_fin',
        'nombre',
        'responsable_clave',
        'detalle',
        'presupuesto_estimado',
    ];

    protected $casts = [
        'dia_inicio' => 'integer',
        'dia_fin' => 'integer',
        'presupuesto_estimado' => 'decimal:2',
    ];

    public function poa(): BelongsTo
    {
        return $this->belongsTo(Poa::class);
    }

    public function responsables(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'poa_actividad_responsables', 'actividad_id', 'usuario_id')->withTimestamps();
    }

    public function detalles(): HasMany
    {
        return $this->hasMany(PoaActividadDetalle::class, 'actividad_id');
    }

    /** Número del mes (1-12) para componer fechas. */
    public function mesNumero(): int
    {
        $map = array_flip(Mes::ALL);

        return $map[$this->mes] + 1;
    }

    /** Fecha completa de inicio (año del POA + mes + día). */
    public function fechaInicioCompleta(): ?string
    {
        if (! $this->poa?->anio || ! $this->dia_inicio) {
            return null;
        }

        return sprintf('%04d-%02d-%02d', $this->poa->anio, $this->mesNumero(), $this->dia_inicio);
    }

    /** Fecha completa de fin (null si es un solo día). */
    public function fechaFinCompleta(): ?string
    {
        if (! $this->poa?->anio || ! $this->dia_fin) {
            return null;
        }

        return sprintf('%04d-%02d-%02d', $this->poa->anio, $this->mesNumero(), $this->dia_fin);
    }
}
