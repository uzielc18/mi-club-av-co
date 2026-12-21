<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

/**
 * Normaliza las claves de las respuestas JSON a camelCase.
 * Convención: la BD usa snake_case; la API expone camelCase (ver docs/api-contract.md).
 */
class CamelCaseJsonResponse
{
    public function handle(Request $request, Closure $next)
    {
        $response = $next($request);

        if ($response instanceof JsonResponse) {
            $response->setData($this->keysToCamel(json_decode($response->getContent(), true)));
        }

        return $response;
    }

    private function keysToCamel(mixed $data): mixed
    {
        if (! is_array($data)) {
            return $data;
        }

        $result = [];
        foreach ($data as $key => $value) {
            $newKey = is_string($key) ? $this->toCamel($key) : $key;
            $result[$newKey] = is_array($value) ? $this->keysToCamel($value) : $value;
        }

        return $result;
    }

    private function toCamel(string $key): string
    {
        return lcfirst(str_replace(' ', '', ucwords(str_replace(['_', '-'], ' ', $key))));
    }
}
