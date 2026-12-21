<?php

namespace App\Http\Requests;

class ClaseRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'clubId' => "$required|exists:clubes,id",
            'nombre' => "$required|string|max:255",
            'edadMin' => "$required|integer|min:1|max:18",
            'edadMax' => "$required|integer|min:1|max:18",
            'instructorId' => 'sometimes|nullable|exists:usuarios,id',
            'activo' => 'sometimes|boolean',
        ];
    }
}
