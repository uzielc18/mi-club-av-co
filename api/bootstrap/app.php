<?php

require_once __DIR__.'/../vendor/autoload.php';

$envDir = dirname(__DIR__);

// Entorno explícito (variable APP_ENV del shell) leído ANTES de cargar .env.
// Permite separar config por entorno: .env (base) + .env.{APP_ENV} (sobreescribe).
$appEnv = getenv('APP_ENV') ?: 'local';

(new Laravel\Lumen\Bootstrap\LoadEnvironmentVariables($envDir))->bootstrap();

$override = $envDir.'/.env.'.$appEnv;
if (file_exists($override)) {
    (new Laravel\Lumen\Bootstrap\LoadEnvironmentVariables($envDir, '.env.'.$appEnv))->bootstrap();
}

date_default_timezone_set(env('APP_TIMEZONE', 'UTC'));

/*
|--------------------------------------------------------------------------
| Create The Application
|--------------------------------------------------------------------------
*/

$app = new Laravel\Lumen\Application(
    dirname(__DIR__)
);

/*
|--------------------------------------------------------------------------
| Register Config Files
|--------------------------------------------------------------------------
*/

$app->configure('app');
$app->configure('database');
$app->configure('cache');
$app->configure('queue');
$app->configure('cors');
$app->configure('jwt');

$app->withFacades();
$app->withEloquent();

/*
|--------------------------------------------------------------------------
| Register Container Bindings
|--------------------------------------------------------------------------
*/

$app->singleton(
    Illuminate\Contracts\Debug\ExceptionHandler::class,
    App\Exceptions\Handler::class
);

$app->singleton(
    Illuminate\Contracts\Console\Kernel::class,
    App\Console\Kernel::class
);

/*
|--------------------------------------------------------------------------
| Register Middleware
|--------------------------------------------------------------------------
| Global: CORS para el frontend Angular y normalización camelCase de
| las respuestas JSON (snake_case en BD ↔ camelCase en la API).
|--------------------------------------------------------------------------
*/

$app->middleware([
    Illuminate\Http\Middleware\HandleCors::class,
    App\Http\Middleware\CamelCaseJsonResponse::class,
]);

$app->routeMiddleware([
    'auth' => App\Http\Middleware\Authenticate::class,
    'role' => App\Http\Middleware\Role::class,
]);

/*
|--------------------------------------------------------------------------
| Register Service Providers
|--------------------------------------------------------------------------
*/

$app->register(App\Providers\AppServiceProvider::class);
$app->register(App\Providers\AuthServiceProvider::class);
$app->register(App\Providers\EventServiceProvider::class);
$app->register(Illuminate\Redis\RedisServiceProvider::class);

/*
|--------------------------------------------------------------------------
| Load The Application Routes
|--------------------------------------------------------------------------
*/

$app->router->get('/', function () {
    return response()->json([
        'service' => config('app.name'),
        'message' => 'Este servicio solo expone una API REST. Usá /api/v1.',
    ]);
});

$app->router->group([
    'namespace' => 'App\Http\Controllers',
    'prefix' => 'api/v1',
], function ($router) {
    require __DIR__.'/../routes/api.php';
});

return $app;
