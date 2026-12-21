<?php

namespace App\Providers;

use Laravel\Lumen\Providers\EventServiceProvider as ServiceProvider;

class EventServiceProvider extends ServiceProvider
{
    /**
     * The event listener mappings for the application.
     * NOTA: este proyecto no usa eventos en segundo plano ni colas.
     *
     * @var array
     */
    protected $listen = [
        //
    ];
}
