<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('poa_actividades', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('poa_id')->constrained('poas')->onDelete('cascade');
            $table->enum('tipo', ['general', 'regular'])->default('general');
            $table->enum('mes', [
                'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
                'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre',
            ]);
            $table->integer('dia_inicio');
            $table->integer('dia_fin')->nullable();
            $table->string('nombre');
            $table->string('responsable_clave')->nullable();
            $table->text('detalle')->nullable();
            $table->decimal('presupuesto_estimado', 12, 2)->default(0);
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('poa_actividades');
    }
};
