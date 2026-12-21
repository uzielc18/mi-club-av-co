<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Pivot actividad ↔ usuarios (responsables específicos, multi-persona).
        Schema::create('poa_actividad_responsables', function (Blueprint $table) {
            $table->foreignUuid('actividad_id')->constrained('poa_actividades')->onDelete('cascade');
            $table->foreignUuid('usuario_id')->constrained('usuarios')->onDelete('cascade');
            $table->primary(['actividad_id', 'usuario_id']);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('poa_actividad_responsables');
    }
};
