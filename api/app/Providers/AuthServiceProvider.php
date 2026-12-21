<?php

namespace App\Providers;

use App\Models\Clase;
use App\Models\Club;
use App\Models\Integrante;
use App\Models\Poa;
use App\Models\Unidad;
use App\Models\User;
use App\Policies\ClasePolicy;
use App\Policies\ClubPolicy;
use App\Policies\IntegrantePolicy;
use App\Policies\PoaPolicy;
use App\Policies\UnidadPolicy;
use App\Policies\UserPolicy;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\ServiceProvider;

class AuthServiceProvider extends ServiceProvider
{
    /**
     * Registra las Policies por modelo.
     * La autenticación (JWT) y el usuario actual se resuelven en el
     * middleware App\Http\Middleware\Authenticate.
     */
    public function boot()
    {
        Gate::policy(Club::class, ClubPolicy::class);
        Gate::policy(Clase::class, ClasePolicy::class);
        Gate::policy(Unidad::class, UnidadPolicy::class);
        Gate::policy(Integrante::class, IntegrantePolicy::class);
        Gate::policy(User::class, UserPolicy::class);
        Gate::policy(Poa::class, PoaPolicy::class);
    }
}
