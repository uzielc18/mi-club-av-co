<?php

namespace App\Enums;

/**
 * Roles del sistema. Valores alineados con packages/shared-types (enums/rol.ts).
 */
final class Rol
{
    public const ADMIN = 'ADMIN';
    public const DIRECTOR = 'DIRECTOR';
    public const INSTRUCTOR = 'INSTRUCTOR';
    public const CONSEJERO = 'CONSEJERO';
    public const PADRE = 'PADRE';

    public static function all(): array
    {
        return [self::ADMIN, self::DIRECTOR, self::INSTRUCTOR, self::CONSEJERO, self::PADRE];
    }
}
