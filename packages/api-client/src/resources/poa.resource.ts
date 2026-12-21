import type {
  ApiListResponse,
  ApiResponse,
  Poa,
  PoaActividad,
  PoaActividadDetalle,
  PoaActividadDetallePayload,
  PoaActividadPayload,
  PoaPayload,
} from '@rigel/shared-types';
import type { HttpClient } from '../http-client';

export interface PoaListParams {
  anio?: number;
  page?: number;
  perPage?: number;
}

/** Recurso del POA (Plan Operativo Anual). */
export class PoaResource {
  constructor(private readonly http: HttpClient) {}

  list(params: PoaListParams = {}): Promise<ApiListResponse<Poa>> {
    return this.http.get<ApiListResponse<Poa>>('/poas', params);
  }

  get(id: string): Promise<ApiResponse<Poa>> {
    return this.http.get<ApiResponse<Poa>>(`/poas/${id}`);
  }

  create(body: PoaPayload): Promise<ApiResponse<Poa>> {
    return this.http.post<ApiResponse<Poa>>('/poas', body);
  }

  update(id: string, body: PoaPayload): Promise<ApiResponse<Poa>> {
    return this.http.patch<ApiResponse<Poa>>(`/poas/${id}`, body);
  }

  remove(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/poas/${id}`);
  }

  createActividad(poaId: string, body: PoaActividadPayload): Promise<ApiResponse<PoaActividad>> {
    return this.http.post<ApiResponse<PoaActividad>>(`/poas/${poaId}/actividades`, body);
  }

  updateActividad(id: string, body: PoaActividadPayload): Promise<ApiResponse<PoaActividad>> {
    return this.http.patch<ApiResponse<PoaActividad>>(`/actividades/${id}`, body);
  }

  removeActividad(id: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/actividades/${id}`);
  }

  saveDetalle(actividadId: string, body: PoaActividadDetallePayload): Promise<ApiResponse<PoaActividadDetalle>> {
    return this.http.put<ApiResponse<PoaActividadDetalle>>(`/actividades/${actividadId}/detalle`, body);
  }

  removeDetalle(actividadId: string, claseId: string): Promise<{ message: string }> {
    return this.http.delete<{ message: string }>(`/actividades/${actividadId}/detalle/${claseId}`);
  }
}
