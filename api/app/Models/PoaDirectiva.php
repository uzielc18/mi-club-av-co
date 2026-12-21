<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class PoaDirectiva extends Model
{
    use HasUuids;

    protected $table = 'poa_directiva';

    protected $keyType = 'string';

    public $incrementing = false;

    protected $fillable = ['poa_id', 'cargo', 'usuario_id'];

    public function poa(): BelongsTo
    {
        return $this->belongsTo(Poa::class);
    }

    public function usuario(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
