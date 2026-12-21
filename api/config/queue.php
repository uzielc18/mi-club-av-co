<?php

return [
    // Este proyecto NO usa colas ni jobs en segundo plano (ver docs/arquitectura.md).
    // Se mantiene el driver "sync" solo para compatibilidad con componentes de Lumen.
    'default' => env('QUEUE_CONNECTION', 'sync'),
    'connections' => [
        'sync' => [
            'driver' => 'sync',
        ],
    ],
];
