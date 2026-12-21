<?php

namespace App\Enums;

/**
 * "Palabra clave" del responsable de una actividad del POA.
 * Catálogo inicial; puede ampliarse desde configuración.
 */
final class ResponsableClave
{
    public const INSTRUCTOR = 'instructor';
    public const DIRECTIVA = 'directiva';
    public const CONSEJEROS = 'consejeros';
    public const MINISTERIO_INFANTIL = 'ministerio_infantil';
    public const PADRES = 'padres';
    public const GENERAL = 'general';

    public static function all(): array
    {
        return [
            self::INSTRUCTOR,
            self::DIRECTIVA,
            self::CONSEJEROS,
            self::MINISTERIO_INFANTIL,
            self::PADRES,
            self::GENERAL,
        ];
    }
}
