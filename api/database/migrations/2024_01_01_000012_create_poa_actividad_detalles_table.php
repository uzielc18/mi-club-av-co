<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Detalle de una actividad "regular": especialidad por clase.
        Schema::create('poa_actividad_detalles', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('actividad_id')->constrained('poa_actividades')->onDelete('cascade');
            $table->foreignUuid('clase_id')->constrained('clases')->onDelete('cascade');
            $table->foreignUuid('especialidad_id')->constrained('especialidades')->onDelete('restrict');
            $table->integer('num_sesiones')->default(1);
            $table->enum('responsable_clave', ['instructor', 'consejeros'])->default('instructor');
            $table->timestamps();
            $table->unique(['actividad_id', 'clase_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('poa_actividad_detalles');
    }
};
