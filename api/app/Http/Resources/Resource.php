<?php

namespace App\Http\Resources;

use Illuminate\Support\Collection;

/**
 * Resource base: convierte modelos a arrays con claves camelCase
 * (la BD usa snake_case; la API expone camelCase, ver docs/api-contract.md).
 */
abstract class Resource
{
    abstract public function toArray(): array;

    /**
     * Convierte una colección de modelos en un array de recursos.
     */
    public static function collection(Collection $items): array
    {
        return $items
            ->map(fn ($item) => (new static($item))->toArray())
            ->values()
            ->all();
    }
}
