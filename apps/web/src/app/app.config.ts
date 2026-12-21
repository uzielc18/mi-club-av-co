import { ApplicationConfig, provideBrowserGlobalErrorListeners } from '@angular/core';
import { provideRouter, withComponentInputBinding } from '@angular/router';
import { ApiClient } from '@rigel/api-client';
import { routes } from './app.routes';

export const appConfig: ApplicationConfig = {
  providers: [
    provideBrowserGlobalErrorListeners(),
    provideRouter(routes, withComponentInputBinding()),
    {
      provide: ApiClient,
      useFactory: () =>
        new ApiClient({
          baseUrl: '/api/v1',
          getAccessToken: () => localStorage.getItem('rigel_access_token'),
        }),
    },
  ],
};
