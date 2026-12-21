<?php

namespace App\Enums;

/**
 * Tipos de club. Valores alineados con packages/shared-types (enums/club-tipo.ts).
 */
final class ClubTipo
{
    public const CONQUISTADORES = 'conquistadores';
    public const AVENTUREROS = 'aventureros';

    public static function all(): array
    {
        return [self::CONQUISTADORES, self::AVENTUREROS];
    }
}
