import type {
  ApiOk,
  PropertyType,
  PropertyValue,
  QueryPayload,
  QueryResult,
  UniversesInfo,
  UniverseState,
} from './types'

const BASE = import.meta.env.VITE_API_URL || '/api'

const enc = encodeURIComponent

interface RequestOptions {
  method?: 'GET' | 'POST' | 'DELETE'
  body?: unknown
}

async function request<T>(path: string, { method = 'GET', body }: RequestOptions = {}): Promise<T> {
  let response: Response
  try {
    response = await fetch(`${BASE}${path}`, {
      method,
      headers: body === undefined ? undefined : { 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
      signal: AbortSignal.timeout(20000),
    })
  } catch {
    throw new Error('No se pudo conectar con el motor Prolog. Ejecuta `swipl web.pl` y vuelve a intentarlo.')
  }

  const raw = await response.text()
  let data: { error?: string } | null = null
  if (raw) {
    try {
      data = JSON.parse(raw) as { error?: string }
    } catch {
      data = null
    }
  }

  if (!response.ok) {
    throw new Error(data?.error || `El motor respondió con error ${response.status}.`)
  }
  return (data ?? ({} as T)) as T
}

export const api = {
  universes: () => request<UniversesInfo>('/universes'),
  createUniverse: (name: string) => request<ApiOk>('/universes', { method: 'POST', body: { name } }),
  loadUniverse: (name: string) => request<ApiOk>(`/universes/${enc(name)}/load`, { method: 'POST' }),
  activateUniverse: (name: string) => request<ApiOk>(`/universes/${enc(name)}/activate`, { method: 'POST' }),
  saveUniverse: (name: string) => request<ApiOk>(`/universes/${enc(name)}/save`, { method: 'POST' }),
  deleteUniverse: (name: string, file = true) =>
    request<ApiOk>(`/universes/${enc(name)}?file=${file}`, { method: 'DELETE' }),
  state: (name: string) => request<UniverseState>(`/universes/${enc(name)}/state`),

  addProperty: (u: string, name: string, type: PropertyType) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/property`, { method: 'POST', body: { name, type } }),
  removeProperty: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/property/${enc(name)}`, { method: 'DELETE' }),
  renameProperty: (u: string, name: string, next: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/property/${enc(name)}/rename`, {
      method: 'POST',
      body: { name: next },
    }),

  addRole: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/role`, { method: 'POST', body: { name } }),
  removeRole: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/role/${enc(name)}`, { method: 'DELETE' }),
  markPrincipal: (u: string, role: string, group: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/role/${enc(role)}/principal`, {
      method: 'POST',
      body: { group },
    }),
  unmarkPrincipal: (u: string, role: string, group: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/role/${enc(role)}/principal/${enc(group)}`, {
      method: 'DELETE',
    }),
  renameRole: (u: string, name: string, next: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/role/${enc(name)}/rename`, {
      method: 'POST',
      body: { name: next },
    }),

  addGroup: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/group`, { method: 'POST', body: { name } }),
  removeGroup: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/group/${enc(name)}`, { method: 'DELETE' }),
  renameGroup: (u: string, name: string, next: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/group/${enc(name)}/rename`, {
      method: 'POST',
      body: { name: next },
    }),

  addRelationshipType: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/relationship_type`, { method: 'POST', body: { name } }),
  removeRelationshipType: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/relationship_type/${enc(name)}`, { method: 'DELETE' }),
  renameRelationshipType: (u: string, name: string, next: string) =>
    request<ApiOk>(`/universes/${enc(u)}/schema/relationship_type/${enc(name)}/rename`, {
      method: 'POST',
      body: { name: next },
    }),

  addCharacter: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character`, { method: 'POST', body: { name } }),
  removeCharacter: (u: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(name)}`, { method: 'DELETE' }),
  renameCharacter: (u: string, name: string, next: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(name)}/rename`, {
      method: 'POST',
      body: { name: next },
    }),

  assignGroup: (u: string, c: string, group: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/group`, { method: 'POST', body: { name: group } }),
  unassignGroup: (u: string, c: string, group: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/group/${enc(group)}`, { method: 'DELETE' }),

  assignRole: (u: string, c: string, role: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/role`, { method: 'POST', body: { name: role } }),
  unassignRole: (u: string, c: string, role: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/role/${enc(role)}`, { method: 'DELETE' }),

  addPropertyValue: (u: string, c: string, name: string, value: PropertyValue) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/property`, {
      method: 'POST',
      body: { name, value },
    }),
  removePropertyValue: (u: string, c: string, name: string, value: PropertyValue) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/property/${enc(name)}/${enc(value)}`, {
      method: 'DELETE',
    }),
  removePropertyValues: (u: string, c: string, name: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/property/${enc(name)}`, { method: 'DELETE' }),

  addRelationship: (u: string, c: string, type: string, other: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/relationship`, {
      method: 'POST',
      body: { type, other },
    }),
  removeRelationship: (u: string, c: string, type: string, other: string) =>
    request<ApiOk>(`/universes/${enc(u)}/character/${enc(c)}/relationship/${enc(type)}/${enc(other)}`, {
      method: 'DELETE',
    }),

  query: (u: string, payload: QueryPayload) =>
    request<QueryResult>(`/universes/${enc(u)}/query`, { method: 'POST', body: payload }),
}
