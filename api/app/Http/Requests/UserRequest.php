<?php

namespace App\Http\Requests;

use App\Enums\Rol;
use Illuminate\Validation\Rule;

class UserRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'nombre' => "$required|string|max:255",
            'apellido' => "$required|string|max:255",
            'email' => [
                $required,
                'email',
                Rule::unique('usuarios', 'email')->ignore($this->request->route('id')),
            ],
            'password' => $this->isCreating() ? 'required|string|min:8' : 'sometimes|nullable|string|min:8',
            'rol' => [$required, Rule::in(Rol::all())],
            'clubId' => 'sometimes|nullable|exists:clubes,id',
            'telefono' => 'sometimes|nullable|string|max:30',
            'activo' => 'sometimes|boolean',
        ];
    }
}
