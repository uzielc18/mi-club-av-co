<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PoaActividadDetalle extends Model
{
    use HasUuids;

    protected $table = 'poa_actividad_detalles';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = ['actividad_id', 'clase_id', 'especialidad_id', 'num_sesiones', 'responsable_clave'];

    protected $casts = [
        'num_sesiones' => 'integer',
    ];

    public function actividad(): BelongsTo
    {
        return $this->belongsTo(PoaActividad::class, 'actividad_id');
    }

    public function clase(): BelongsTo
    {
        return $this->belongsTo(Clase::class);
    }

    public function especialidad(): BelongsTo
    {
        return $this->belongsTo(Especialidad::class);
    }
}
