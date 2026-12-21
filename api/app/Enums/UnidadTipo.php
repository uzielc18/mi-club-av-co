<?php

namespace App\Enums;

/**
 * Tipos de unidad. Valores alineados con packages/shared-types (enums/unidad-tipo.ts).
 */
final class UnidadTipo
{
    public const HOMBRES = 'H';
    public const MUJERES = 'M';
    public const MIXTA = 'Mixta';

    public static function all(): array
    {
        return [self::HOMBRES, self::MUJERES, self::MIXTA];
    }
}
