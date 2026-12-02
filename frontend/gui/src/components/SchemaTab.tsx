import { useState, type FormEvent } from 'react'
import type { PropertyType, UniverseState } from '../lib/types'
import { pretty } from '../lib/format'
import {
  Badge,
  Button,
  Empty,
  Field,
  IconPencil,
  IconPlus,
  IconStar,
  IconX,
  Panel,
  Select,
  TextInput,
} from './ui'

export interface SchemaActions {
  addProperty: (name: string, type: PropertyType) => Promise<boolean>
  removeProperty: (name: string) => void
  renameProperty: (name: string, next: string) => Promise<boolean>
  addRole: (name: string) => Promise<boolean>
  removeRole: (name: string) => void
  renameRole: (name: string, next: string) => Promise<boolean>
  markPrincipal: (role: string, group: string) => Promise<boolean>
  unmarkPrincipal: (role: string, group: string) => void
  addGroup: (name: string) => Promise<boolean>
  removeGroup: (name: string) => void
  renameGroup: (name: string, next: string) => Promise<boolean>
  addRelationshipType: (name: string) => Promise<boolean>
  removeRelationshipType: (name: string) => void
  renameRelationshipType: (name: string, next: string) => Promise<boolean>
}

export default function SchemaTab({
  state,
  actions,
  busy,
}: {
  state: UniverseState
  actions: SchemaActions
  busy: boolean
}) {
  const [propertyName, setPropertyName] = useState('')
  const [propertyType, setPropertyType] = useState<PropertyType>('number')
  const [roleName, setRoleName] = useState('')
  const [principalRole, setPrincipalRole] = useState('')
  const [principalGroup, setPrincipalGroup] = useState('')
  const [groupName, setGroupName] = useState('')
  const [relationshipName, setRelationshipName] = useState('')

  const submitProperty = async (event: FormEvent) => {
    event.preventDefault()
    if (!propertyName.trim()) return
    if (await actions.addProperty(propertyName.trim(), propertyType)) setPropertyName('')
  }

  const submitRole = async (event: FormEvent) => {
    event.preventDefault()
    if (!roleName.trim()) return
    if (await actions.addRole(roleName.trim())) setRoleName('')
  }

  const submitPrincipal = async (event: FormEvent) => {
    event.preventDefault()
    if (!principalRole || !principalGroup) return
    if (await actions.markPrincipal(principalRole, principalGroup)) {
      // Se conserva el rol para poder marcarlo como principal en otros grupos.
      setPrincipalGroup('')
    }
  }

  const submitGroup = async (event: FormEvent) => {
    event.preventDefault()
    if (!groupName.trim()) return
    if (await actions.addGroup(groupName.trim())) setGroupName('')
  }

  const submitRelationship = async (event: FormEvent) => {
    event.preventDefault()
    if (!relationshipName.trim()) return
    if (await actions.addRelationshipType(relationshipName.trim())) setRelationshipName('')
  }

  const promptRename = (label: string, current: string, action: (next: string) => void) => {
    const next = window.prompt(`Nuevo nombre para ${label}:`, current)
    const clean = next?.trim()
    if (!clean || clean === current) return
    void action(clean)
  }

  const principalRoles = state.roles.filter((role) => role.principalGroups.length > 0)
  const selectedRole = state.roles.find((role) => role.name === principalRole)
  const alreadyPrincipal = selectedRole?.principalGroups.includes(principalGroup) ?? false

  return (
    <div className="grid gap-6 lg:grid-cols-2">
      <Panel title="Propiedades" accent="cyan" count={state.properties.length}>
        <div className="space-y-2">
          {state.properties.length === 0 ? (
            <Empty>Sin propiedades todavía.</Empty>
          ) : (
            state.properties.map((property) => (
              <div
                key={property.name}
                className="flex items-center justify-between gap-3 rounded-lg border border-slate-800/70 bg-slate-950/40 px-3 py-2"
              >
                <span className="truncate text-sm text-slate-200">{pretty(property.name)}</span>
                <div className="flex items-center gap-2">
                  <Badge tone={property.type === 'number' ? 'cyan' : 'amber'}>
                    {property.type === 'number' ? 'número' : 'texto'}
                  </Badge>
                  <button
                    type="button"
                    onClick={() => promptRename(`la propiedad "${pretty(property.name)}"`, property.name, (next) => actions.renameProperty(property.name, next))}
                    aria-label={`Renombrar ${pretty(property.name)}`}
                    className="rounded p-1 text-slate-600 transition hover:bg-cyan-400/10 hover:text-cyan-300"
                  >
                    <IconPencil className="h-3.5 w-3.5" />
                  </button>
                  <button
                    type="button"
                    onClick={() => {
                      if (window.confirm(`¿Eliminar la propiedad "${pretty(property.name)}" y todos sus valores?`)) {
                        actions.removeProperty(property.name)
                      }
                    }}
                    aria-label={`Eliminar ${pretty(property.name)}`}
                    className="rounded p-1 text-slate-600 transition hover:bg-rose-500/10 hover:text-rose-300"
                  >
                    <IconX className="h-3.5 w-3.5" />
                  </button>
                </div>
              </div>
            ))
          )}
        </div>

        <form onSubmit={submitProperty} className="mt-5 space-y-3">
          <Field label="Nombre">
            <TextInput
              value={propertyName}
              onChange={(event) => setPropertyName(event.target.value)}
              placeholder="ej.: recompensa"
            />
          </Field>
          <Field label="Tipo">
            <Select
              value={propertyType}
              onChange={(event) => setPropertyType(event.target.value as PropertyType)}
            >
              <option value="number">Número (se puede sumar y rankear)</option>
              <option value="text">Texto</option>
            </Select>
          </Field>
          <Button tone="cyan" type="submit" disabled={busy || !propertyName.trim()}>
            <IconPlus className="h-3.5 w-3.5" />
            Añadir propiedad
          </Button>
        </form>
      </Panel>

      <Panel title="Roles" accent="magenta" count={state.roles.length}>
        <div className="flex flex-wrap gap-2">
          {state.roles.length === 0 ? (
            <Empty>Sin roles todavía.</Empty>
          ) : (
            state.roles.map((role) => (
              <span key={role.name} className="inline-flex items-center gap-1">
                <Badge
                  tone={role.principalGroups.length > 0 ? 'amber' : 'magenta'}
                  onRemove={() => {
                    if (window.confirm(`¿Eliminar el rol "${pretty(role.name)}" y sus asignaciones?`)) {
                      actions.removeRole(role.name)
                    }
                  }}
                  removeLabel={`Eliminar ${pretty(role.name)}`}
                >
                  {role.principalGroups.length > 0 && <IconStar className="h-3 w-3 shrink-0" />}
                  {pretty(role.name)}
                </Badge>
                <button
                  type="button"
                  onClick={() => promptRename(`el rol "${pretty(role.name)}"`, role.name, (next) => actions.renameRole(role.name, next))}
                  aria-label={`Renombrar ${pretty(role.name)}`}
                  className="rounded p-1 text-slate-600 transition hover:bg-fuchsia-400/10 hover:text-fuchsia-300"
                >
                  <IconPencil className="h-3 w-3" />
                </button>
              </span>
            ))
          )}
        </div>
        <p className="mt-3 text-[11px] text-slate-500">
          <IconStar className="mr-1 inline h-2.5 w-2.5 text-amber-300" />
          rol principal en al menos un grupo
        </p>

        {principalRoles.length > 0 && (
          <div className="mt-3 space-y-1.5 rounded-lg border border-slate-800/70 bg-slate-950/40 p-3">
            {principalRoles.map((role) => (
              <div key={role.name} className="flex flex-wrap items-center gap-1.5 text-xs">
                <span className="text-slate-300">{pretty(role.name)}</span>
                <span className="text-slate-500">principal en</span>
                {role.principalGroups.map((group) => (
                  <Badge
                    key={group}
                    tone="amber"
                    className="!px-2 !py-0.5 !text-[10px]"
                    onRemove={() => actions.unmarkPrincipal(role.name, group)}
                    removeLabel={`Quitar principalidad de ${pretty(role.name)} en ${pretty(group)}`}
                  >
                    {pretty(group)}
                  </Badge>
                ))}
              </div>
            ))}
          </div>
        )}

        <form onSubmit={submitRole} className="mt-5 space-y-3">
          <Field label="Nombre">
            <TextInput
              value={roleName}
              onChange={(event) => setRoleName(event.target.value)}
              placeholder="ej.: capitán"
            />
          </Field>
          <Button tone="magenta" type="submit" disabled={busy || !roleName.trim()}>
            <IconPlus className="h-3.5 w-3.5" />
            Añadir rol
          </Button>
        </form>

        <form onSubmit={submitPrincipal} className="mt-5 border-t border-slate-800/60 pt-4">
          <p className="label mb-2">Marcar rol principal en un grupo</p>
          <div className="grid gap-2 sm:grid-cols-2">
            <Field label="Rol">
              <Select
                value={principalRole}
                onChange={(event) => setPrincipalRole(event.target.value)}
                disabled={state.roles.length === 0}
              >
                <option value="">Elige un rol…</option>
                {state.roles.map((role) => (
                  <option key={role.name} value={role.name}>
                    {pretty(role.name)}
                  </option>
                ))}
              </Select>
            </Field>
            <Field label="Grupo">
              <Select
                value={principalGroup}
                onChange={(event) => setPrincipalGroup(event.target.value)}
                disabled={state.groups.length === 0}
              >
                <option value="">Elige un grupo…</option>
                {state.groups.map((group) => (
                  <option key={group.name} value={group.name}>
                    {pretty(group.name)}
                  </option>
                ))}
              </Select>
            </Field>
          </div>
          {alreadyPrincipal ? (
            <p className="mt-2 text-xs text-amber-300">
              Ese rol ya es principal en ese grupo.
            </p>
          ) : (
            <Button
              tone="amber"
              type="submit"
              className="mt-3"
              disabled={busy || !principalRole || !principalGroup}
            >
              <IconStar className="h-3.5 w-3.5" />
              Marcar principal
            </Button>
          )}
        </form>
      </Panel>

      <Panel title="Grupos" accent="cyan" count={state.groups.length}>
        <div className="flex flex-wrap gap-2">
          {state.groups.length === 0 ? (
            <Empty>Sin grupos todavía.</Empty>
          ) : (
            state.groups.map((group) => (
              <span key={group.name} className="inline-flex items-center gap-1">
                <Badge
                  tone="cyan"
                  onRemove={() => {
                    if (window.confirm(`¿Eliminar el grupo "${pretty(group.name)}" y sus pertenencias?`)) {
                      actions.removeGroup(group.name)
                    }
                  }}
                  removeLabel={`Eliminar ${pretty(group.name)}`}
                >
                  {pretty(group.name)}
                </Badge>
                <button
                  type="button"
                  onClick={() => promptRename(`el grupo "${pretty(group.name)}"`, group.name, (next) => actions.renameGroup(group.name, next))}
                  aria-label={`Renombrar ${pretty(group.name)}`}
                  className="rounded p-1 text-slate-600 transition hover:bg-cyan-400/10 hover:text-cyan-300"
                >
                  <IconPencil className="h-3 w-3" />
                </button>
              </span>
            ))
          )}
        </div>

        <form onSubmit={submitGroup} className="mt-5 flex flex-wrap items-end gap-2">
          <Field label="Nuevo grupo" className="min-w-[180px] flex-1">
            <TextInput
              value={groupName}
              onChange={(event) => setGroupName(event.target.value)}
              placeholder="ej.: tripulación, clan, equipo"
            />
          </Field>
          <Button tone="cyan" type="submit" disabled={busy || !groupName.trim()}>
            Añadir
          </Button>
        </form>
      </Panel>

      <Panel title="Tipos de relación" accent="lime" count={state.relationshipTypes.length}>
        <div className="flex flex-wrap gap-2">
          {state.relationshipTypes.length === 0 ? (
            <Empty>Sin tipos de relación todavía.</Empty>
          ) : (
            state.relationshipTypes.map((type) => (
              <span key={type.name} className="inline-flex items-center gap-1">
                <Badge
                  tone="lime"
                  onRemove={() => {
                    if (window.confirm(`¿Eliminar el tipo "${pretty(type.name)}" y sus relaciones?`)) {
                      actions.removeRelationshipType(type.name)
                    }
                  }}
                  removeLabel={`Eliminar ${pretty(type.name)}`}
                >
                  {pretty(type.name)}
                </Badge>
                <button
                  type="button"
                  onClick={() => promptRename(`el tipo "${pretty(type.name)}"`, type.name, (next) => actions.renameRelationshipType(type.name, next))}
                  aria-label={`Renombrar ${pretty(type.name)}`}
                  className="rounded p-1 text-slate-600 transition hover:bg-lime-400/10 hover:text-lime-300"
                >
                  <IconPencil className="h-3 w-3" />
                </button>
              </span>
            ))
          )}
        </div>

        <form onSubmit={submitRelationship} className="mt-5 flex flex-wrap items-end gap-2">
          <Field label="Nuevo tipo" className="min-w-[180px] flex-1">
            <TextInput
              value={relationshipName}
              onChange={(event) => setRelationshipName(event.target.value)}
              placeholder="ej.: enemigo, rival, aliado"
            />
          </Field>
          <Button tone="lime" type="submit" disabled={busy || !relationshipName.trim()}>
            Añadir
          </Button>
        </form>
      </Panel>
    </div>
  )
}
