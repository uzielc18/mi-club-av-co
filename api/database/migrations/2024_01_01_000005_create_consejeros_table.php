<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Pivot usuario ↔ unidad (consejeros). 2 por unidad (regla de dominio).
        Schema::create('consejeros', function (Blueprint $table) {
            $table->foreignUuid('unidad_id')->constrained('unidades')->onDelete('cascade');
            $table->foreignUuid('usuario_id')->constrained('usuarios')->onDelete('cascade');
            $table->primary(['unidad_id', 'usuario_id']);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('consejeros');
    }
};
