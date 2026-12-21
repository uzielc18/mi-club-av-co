<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('poa_directiva', function (Blueprint $table) {
            $table->uuid('id')->primary();
            $table->foreignUuid('poa_id')->constrained('poas')->onDelete('cascade');
            $table->enum('cargo', ['directora', 'asociada', 'secretaria', 'tesorera']);
            $table->foreignUuid('usuario_id')->constrained('usuarios')->onDelete('cascade');
            $table->timestamps();
            $table->unique(['poa_id', 'cargo', 'usuario_id']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('poa_directiva');
    }
};
