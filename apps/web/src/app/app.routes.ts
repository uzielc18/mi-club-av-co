import { Routes } from '@angular/router';
import { authGuard } from './core/auth/auth.guard';
import { LoginPageComponent } from './features/auth/login-page.component';
import { ShellComponent } from './features/layout/shell.component';
import { DashboardComponent } from './features/dashboard/dashboard.component';

import { ClubListComponent } from './features/admin/clubes/club-list.component';
import { ClubFormComponent } from './features/admin/clubes/club-form.component';
import { ClaseListComponent } from './features/admin/clases/clase-list.component';
import { ClaseFormComponent } from './features/admin/clases/clase-form.component';
import { UnidadListComponent } from './features/admin/unidades/unidad-list.component';
import { UnidadFormComponent } from './features/admin/unidades/unidad-form.component';
import { IntegranteListComponent } from './features/admin/integrantes/integrante-list.component';
import { IntegranteFormComponent } from './features/admin/integrantes/integrante-form.component';
import { UsuarioListComponent } from './features/admin/usuarios/usuario-list.component';
import { UsuarioFormComponent } from './features/admin/usuarios/usuario-form.component';
import { PoaListComponent } from './features/admin/poas/poa-list.component';
import { PoaFormComponent } from './features/admin/poas/poa-form.component';
import { PoaVerComponent } from './features/admin/poas/poa-ver.component';
import { MisRegularesComponent } from './features/admin/poas/mis-regulares.component';
import { EspecialidadListComponent } from './features/admin/especialidades/especialidad-list.component';

export const routes: Routes = [
  { path: 'login', component: LoginPageComponent },
  {
    path: '',
    component: ShellComponent,
    canActivate: [authGuard],
    children: [
      { path: '', component: DashboardComponent },

      // ===== Módulo Admin (CRUDs) =====
      { path: 'admin/clubes', component: ClubListComponent },
      { path: 'admin/clubes/new', component: ClubFormComponent },
      { path: 'admin/clubes/:id', component: ClubFormComponent },

      { path: 'admin/clases', component: ClaseListComponent },
      { path: 'admin/clases/new', component: ClaseFormComponent },
      { path: 'admin/clases/:id', component: ClaseFormComponent },

      { path: 'admin/unidades', component: UnidadListComponent },
      { path: 'admin/unidades/new', component: UnidadFormComponent },
      { path: 'admin/unidades/:id', component: UnidadFormComponent },

      { path: 'admin/integrantes', component: IntegranteListComponent },
      { path: 'admin/integrantes/new', component: IntegranteFormComponent },
      { path: 'admin/integrantes/:id', component: IntegranteFormComponent },

      { path: 'admin/usuarios', component: UsuarioListComponent },
      { path: 'admin/usuarios/new', component: UsuarioFormComponent },
      { path: 'admin/usuarios/:id', component: UsuarioFormComponent },

      { path: 'admin/poas', component: PoaListComponent },
      { path: 'admin/poas/new', component: PoaFormComponent },
      { path: 'admin/poas/:id', component: PoaVerComponent },
      { path: 'admin/poas/:id/editar', component: PoaFormComponent },

      { path: 'mis-regulares', component: MisRegularesComponent },
      { path: 'especialidades', component: EspecialidadListComponent },
    ],
  },
  { path: '**', redirectTo: '' },
];
