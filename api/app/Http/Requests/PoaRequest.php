<?php

namespace App\Http\Requests;

class PoaRequest extends FormRequest
{
    public function rules(): array
    {
        $required = $this->isCreating() ? 'required' : 'sometimes';

        return [
            'clubId' => 'sometimes|exists:clubes,id',
            'anio' => "$required|integer|min:2000|max:2100",
            'objetivo' => 'sometimes|nullable|string',
            'metaParticipantes' => 'sometimes|integer|min:0',
            'metaMiembros' => 'sometimes|integer|min:0',
            'metaEstudiantesBiblia' => 'sometimes|integer|min:0',
            'metaBautismos' => 'sometimes|integer|min:0',
            'estado' => 'sometimes|in:borrador,enviado,aprobado,rechazado',
            'directiva' => 'sometimes|array',
            'directiva.*.cargo' => 'required_with:directiva|in:directora,asociada,secretaria,tesorera',
            'directiva.*.usuarioId' => 'required_with:directiva|exists:usuarios,id',
        ];
    }
}
