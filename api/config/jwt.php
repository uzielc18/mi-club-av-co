<?php

return [
    // Clave secreta para firmar tokens (HS256).
    'secret' => env('JWT_SECRET'),
    'algo' => 'HS256',
    // TTL del access token en segundos (1 hora por defecto).
    'ttl' => (int) env('JWT_TTL', 3600),
    // TTL del refresh token en segundos (30 días por defecto).
    'refresh_ttl' => (int) env('JWT_REFRESH_TTL', 2592000),
    'issuer' => env('APP_NAME', 'rigel-api'),
];
