import { useState, type FormEvent } from 'react'
import type { PropertyType, UniverseState } from '../lib/types'
import { pretty } from '../lib/format'
import {
  Badge,
  Button,
  Empty,
  Field,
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
  addRole: (name: string, principal: boolean) => Promise<boolean>
  removeRole: (name: string) => void
  addGroup: (name: string) => Promise<boolean>
  removeGroup: (name: string) => void
  addRelationshipType: (name: string) => Promise<boolean>
  removeRelationshipType: (name: string) => void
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
  const [principal, setPrincipal] = useState(false)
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
    if (await actions.addRole(roleName.trim(), principal)) {
      setRoleName('')
      setPrincipal(false)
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
              <Badge
                key={role.name}
                tone={role.principal ? 'amber' : 'magenta'}
                onRemove={() => {
                  if (window.confirm(`¿Eliminar el rol "${pretty(role.name)}" y sus asignaciones?`)) {
                    actions.removeRole(role.name)
                  }
                }}
                removeLabel={`Eliminar ${pretty(role.name)}`}
              >
                {role.principal && <IconStar className="h-3 w-3 shrink-0" />}
                {pretty(role.name)}
              </Badge>
            ))
          )}
        </div>
        <p className="mt-3 text-[11px] text-slate-500">
          <IconStar className="mr-1 inline h-2.5 w-2.5 text-amber-300" />
          rol principal
        </p>

        <form onSubmit={submitRole} className="mt-5 space-y-3">
          <Field label="Nombre">
            <TextInput
              value={roleName}
              onChange={(event) => setRoleName(event.target.value)}
              placeholder="ej.: capitán"
            />
          </Field>
          <label className="flex cursor-pointer items-center gap-2 text-sm text-slate-300">
            <input
              type="checkbox"
              checked={principal}
              onChange={(event) => setPrincipal(event.target.checked)}
              className="h-4 w-4 rounded border-slate-600 bg-slate-900 accent-fuchsia-400"
            />
            Es un rol principal
          </label>
          <Button tone="magenta" type="submit" disabled={busy || !roleName.trim()}>
            <IconPlus className="h-3.5 w-3.5" />
            Añadir rol
          </Button>
        </form>
      </Panel>

      <Panel title="Grupos" accent="cyan" count={state.groups.length}>
        <div className="flex flex-wrap gap-2">
          {state.groups.length === 0 ? (
            <Empty>Sin grupos todavía.</Empty>
          ) : (
            state.groups.map((group) => (
              <Badge
                key={group.name}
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
              <Badge
                key={type.name}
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
