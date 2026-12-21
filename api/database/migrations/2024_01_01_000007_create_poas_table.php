<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('poas', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('club_id')->constrained('clubes')->onDelete('cascade');
            $table->integer('anio');
            $table->text('objetivo')->nullable();
            $table->integer('meta_participantes')->default(0);
            $table->integer('meta_miembros')->default(0);
            $table->integer('meta_estudiantes_biblia')->default(0);
            $table->integer('meta_bautismos')->default(0);
            $table->enum('estado', ['borrador', 'enviado', 'aprobado', 'rechazado'])->default('borrador');
            $table->timestamps();
            $table->unique(['club_id', 'anio']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('poas');
    }
};
