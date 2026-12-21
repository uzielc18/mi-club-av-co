<?php

namespace App\Http\Requests;

use App\Enums\ClubTipo;
use Illuminate\Validation\Rule;

class ClubRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'nombre' => "$required|string|max:255",
            'tipo' => [$required, Rule::in(ClubTipo::all())],
            'activo' => 'sometimes|boolean',
        ];
    }
}
