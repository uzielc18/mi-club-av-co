<?php

namespace App\Providers;

use App\Services\AuthService;
use App\Services\IntegranteService;
use App\Services\JwtService;
use App\Services\PoaService;
use App\Services\UnidadService;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services (lógica de negocio).
     */
    public function register()
    {
        $this->app->singleton(JwtService::class, fn () => new JwtService());
        $this->app->singleton(AuthService::class, fn ($app) => new AuthService($app->make(JwtService::class)));
        $this->app->singleton(UnidadService::class, fn () => new UnidadService());
        $this->app->singleton(IntegranteService::class, fn () => new IntegranteService());
        $this->app->singleton(PoaService::class, fn () => new PoaService());
    }
}
