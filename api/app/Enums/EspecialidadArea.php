<?php

namespace App\Enums;

/** Áreas de las especialidades de Aventureros. */
final class EspecialidadArea
{
    public const AM = 'AM'; // Artes y Manualidades
    public const HD = 'HD'; // Habilidades Domésticas
    public const EN = 'EN'; // Estudio de la Naturaleza
    public const AR = 'AR'; // Actividades Recreativas
    public const AE = 'AE'; // Actividades Espirituales

    public static function all(): array
    {
        return [self::AM, self::HD, self::EN, self::AR, self::AE];
    }

    public static function labels(): array
    {
        return [
            self::AM => 'Artes y Manualidades',
            self::HD => 'Habilidades Domésticas',
            self::EN => 'Estudio de la Naturaleza',
            self::AR => 'Actividades Recreativas',
            self::AE => 'Actividades Espirituales',
        ];
    }
}
