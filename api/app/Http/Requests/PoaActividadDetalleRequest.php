<?php

namespace App\Http\Requests;

class PoaActividadDetalleRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'claseId' => 'required|exists:clases,id',
            'especialidadId' => 'required|exists:especialidades,id',
            'numSesiones' => 'required|integer|min:1',
            'responsableClave' => 'sometimes|in:instructor,consejeros',
        ];
    }
}
