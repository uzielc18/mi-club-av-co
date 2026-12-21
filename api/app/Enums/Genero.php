<?php

namespace App\Enums;

/**
 * Género de un integrante. Valores alineados con packages/shared-types (enums/genero.ts).
 */
final class Genero
{
    public const MASCULINO = 'M';
    public const FEMENINO = 'F';

    public static function all(): array
    {
        return [self::MASCULINO, self::FEMENINO];
    }
}
