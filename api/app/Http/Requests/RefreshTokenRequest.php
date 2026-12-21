<?php

namespace App\Http\Requests;

class RefreshTokenRequest extends FormRequest
{
    public function rules(): array
    {
        return [
            'refreshToken' => 'required|string',
        ];
    }
}
