<?php

/** @var \Laravel\Lumen\Routing\Router $router */

/*
|--------------------------------------------------------------------------
| API Routes — prefijo global: /api/v1 (ver bootstrap/app.php)
|--------------------------------------------------------------------------
| Rutas en kebab-case plural. Respuestas en camelCase.
| Autorización por Policies (ver app/Policies); el rol ADMIN tiene acceso total.
*/

$router->get('/', function () {
    return [
        'name' => config('app.name'),
        'version' => '1',
    ];
});

/*
|--------------------------------------------------------------------------
| AUTH
|--------------------------------------------------------------------------
*/
$router->group(['prefix' => 'auth'], function () use ($router) {
    $router->post('login', 'AuthController@login');
    $router->post('register', 'AuthController@register');
    $router->post('refresh', 'AuthController@refresh');
    $router->post('logout', 'AuthController@logout');
    $router->get('me', ['middleware' => 'auth', 'uses' => 'AuthController@me']);
});

/*
|--------------------------------------------------------------------------
| PÚBLICO (sin login) — servir el logotipo de una especialidad (<img>)
|--------------------------------------------------------------------------
*/
$router->get('especialidades/{id}/logotipo', 'EspecialidadController@showLogotipo');

/*
|--------------------------------------------------------------------------
| PROTEGIDO (requiere JWT)
|--------------------------------------------------------------------------
*/
$router->group(['middleware' => 'auth'], function () use ($router) {
    // Clubes
    $router->get('clubes', 'ClubController@index');
    $router->get('clubes/{id}', 'ClubController@show');
    $router->post('clubes', 'ClubController@store');
    $router->patch('clubes/{id}', 'ClubController@update');
    $router->delete('clubes/{id}', 'ClubController@destroy');

    // Clases
    $router->get('clases', 'ClaseController@index');
    $router->get('clases/mine', 'ClaseController@mine');
    $router->get('clases/{id}', 'ClaseController@show');
    $router->post('clases', 'ClaseController@store');
    $router->patch('clases/{id}', 'ClaseController@update');
    $router->delete('clases/{id}', 'ClaseController@destroy');

    // Unidades
    $router->get('unidades', 'UnidadController@index');
    $router->get('unidades/{id}', 'UnidadController@show');
    $router->post('unidades', 'UnidadController@store');
    $router->patch('unidades/{id}', 'UnidadController@update');
    $router->delete('unidades/{id}', 'UnidadController@destroy');

    // Integrantes
    $router->get('integrantes', 'IntegranteController@index');
    $router->get('integrantes/{id}', 'IntegranteController@show');
    $router->post('integrantes', 'IntegranteController@store');
    $router->patch('integrantes/{id}', 'IntegranteController@update');
    $router->delete('integrantes/{id}', 'IntegranteController@destroy');

    // Usuarios (solo ADMIN; vía policy)
    $router->get('usuarios', 'UsuarioController@index');
    $router->get('usuarios/{id}', 'UsuarioController@show');
    $router->post('usuarios', 'UsuarioController@store');
    $router->patch('usuarios/{id}', 'UsuarioController@update');
    $router->delete('usuarios/{id}', 'UsuarioController@destroy');

    // POA (Plan Operativo Anual)
    $router->get('poas', 'PoaController@index');
    $router->get('poas/{id}', 'PoaController@show');
    $router->post('poas', 'PoaController@store');
    $router->patch('poas/{id}', 'PoaController@update');
    $router->delete('poas/{id}', 'PoaController@destroy');

    // Actividades del POA
    $router->post('poas/{poaId}/actividades', 'PoaActividadController@store');
    $router->patch('actividades/{id}', 'PoaActividadController@update');
    $router->delete('actividades/{id}', 'PoaActividadController@destroy');

    // Detalle de actividad regular (especialidad por clase)
    $router->put('actividades/{actividadId}/detalle', 'PoaActividadController@saveDetalle');
    $router->delete('actividades/{actividadId}/detalle/{claseId}', 'PoaActividadController@destroyDetalle');

    // Especialidades (catálogo)
    $router->get('especialidades', 'EspecialidadController@index');
    $router->get('especialidades/{id}', 'EspecialidadController@show');
    $router->put('especialidades/{id}', 'EspecialidadController@update');
    $router->post('especialidades/{id}/logotipo', 'EspecialidadController@uploadLogotipo');
});
