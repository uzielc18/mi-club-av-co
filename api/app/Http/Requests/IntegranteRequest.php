<?php

namespace App\Http\Requests;

use App\Enums\Genero;
use Illuminate\Validation\Rule;

class IntegranteRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'unidadId' => "$required|exists:unidades,id",
            'nombre' => "$required|string|max:255",
            'apellido' => "$required|string|max:255",
            'fechaNacimiento' => "$required|date|before:today",
            'genero' => [$required, Rule::in(Genero::all())],
            'activo' => 'sometimes|boolean',
        ];
    }
}
