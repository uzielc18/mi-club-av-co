import { HttpClient, type ApiClientConfig } from './http-client';
import { AuthResource } from './resources/auth.resource';
import { ClubResource } from './resources/club.resource';
import { ClaseResource } from './resources/clase.resource';
import { UnidadResource } from './resources/unidad.resource';
import { IntegranteResource } from './resources/integrante.resource';
import { UsuarioResource } from './resources/usuario.resource';
import { PoaResource } from './resources/poa.resource';
import { EspecialidadResource } from './resources/especialidad.resource';

/** Cliente API agregado: agrupa todos los recursos bajo una única configuración. */
export class ApiClient {
  readonly auth: AuthResource;
  readonly clubes: ClubResource;
  readonly clases: ClaseResource;
  readonly unidades: UnidadResource;
  readonly integrantes: IntegranteResource;
  readonly usuarios: UsuarioResource;
  readonly poas: PoaResource;
  readonly especialidades: EspecialidadResource;

  constructor(config: ApiClientConfig = {}) {
    const http = new HttpClient(config);
    this.auth = new AuthResource(http);
    this.clubes = new ClubResource(http);
    this.clases = new ClaseResource(http);
    this.unidades = new UnidadResource(http);
    this.integrantes = new IntegranteResource(http);
    this.usuarios = new UsuarioResource(http);
    this.poas = new PoaResource(http);
    this.especialidades = new EspecialidadResource(http);
  }
}

export { HttpClient, ApiClientError, type ApiClientConfig } from './http-client';
export { API_BASE_URL, endpoint } from './endpoints';
export { type PaginationParams, type Paginated, type PaginationMeta } from './pagination';
export * from './resources/auth.resource';
export * from './resources/club.resource';
export * from './resources/clase.resource';
export * from './resources/unidad.resource';
export * from './resources/integrante.resource';
export * from './resources/usuario.resource';
export * from './resources/poa.resource';
export * from './resources/especialidad.resource';
