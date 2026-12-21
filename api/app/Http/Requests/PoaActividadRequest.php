<?php

namespace App\Http\Requests;

use App\Enums\Mes;
use Illuminate\Validation\Rule;

class PoaActividadRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'mes' => [$required, Rule::in(Mes::ALL)],
            'tipo' => 'sometimes|in:general,regular',
            'diaInicio' => "$required|integer|between:1,31",
            'diaFin' => 'sometimes|nullable|integer|between:1,31',
            'nombre' => "$required|string|max:255",
            'responsableClave' => 'sometimes|nullable|string|max:100',
            'responsableIds' => 'sometimes|array',
            'responsableIds.*' => 'string|exists:usuarios,id',
            'detalle' => 'sometimes|nullable|string',
            'presupuestoEstimado' => 'sometimes|numeric|min:0',
        ];
    }
}
