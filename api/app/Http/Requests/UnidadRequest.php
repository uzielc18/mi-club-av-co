<?php

namespace App\Http\Requests;

use App\Enums\UnidadTipo;
use Illuminate\Validation\Rule;

class UnidadRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'claseId' => "$required|exists:clases,id",
            'nombre' => "$required|string|max:255",
            'tipo' => [$required, Rule::in(UnidadTipo::all())],
            'consejeroIds' => "$required|array|size:2",
            'consejeroIds.*' => 'string|exists:usuarios,id',
            'activo' => 'sometimes|boolean',
        ];
    }
}
