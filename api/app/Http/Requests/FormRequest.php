<?php

namespace App\Http\Requests;

use Illuminate\Contracts\Validation\Validator;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

/**
 * Base de peticiones de validación (equivalente a FormRequest de Laravel).
 *
 * Lumen 10 no incluye illuminate/foundation, por lo que NO se inyecta la
 * petición en subclases de Request. Esta clase encapsula las reglas y expone
 * `FormRequest::validate($request)` que lanza ValidationException (422).
 */
abstract class FormRequest
{
    protected Request $request;

    public function __construct(Request $request)
    {
        $this->request = $request;
    }

    abstract public function rules(): array;

    public function messages(): array
    {
        return [];
    }

    protected function isCreating(): bool
    {
        return $this->request->isMethod('post');
    }

    /**
     * Valida la petición y devuelve solo los campos validados (camelCase).
     */
    public static function validate(Request $request): array
    {
        $instance = new static($request);

        $validator = app('validator')->make(
            $request->all(),
            $instance->rules(),
            $instance->messages()
        );

        if ($validator->fails()) {
            throw new ValidationException($validator);
        }

        return $validator->validated();
    }
}
