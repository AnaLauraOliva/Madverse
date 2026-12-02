import { useEffect, useMemo, useState, type FormEvent } from 'react'
import type { Character, PropertyValue, UniverseState } from '../lib/types'
import { normalizeForSearch, pretty, valueLabel } from '../lib/format'
import {
  Badge,
  Button,
  Empty,
  Field,
  IconPencil,
  IconPlus,
  IconSearch,
  IconStar,
  IconTrash,
  Panel,
  Select,
  TextInput,
} from './ui'

export interface CharacterActions {
  addCharacter: (name: string) => Promise<boolean>
  removeCharacter: (name: string) => void
  renameCharacter: (name: string, next: string) => Promise<boolean>
  assignGroup: (character: string, group: string) => Promise<boolean>
  unassignGroup: (character: string, group: string) => void
  assignRole: (character: string, role: string) => Promise<boolean>
  unassignRole: (character: string, role: string) => void
  addPropertyValue: (character: string, name: string, value: PropertyValue) => Promise<boolean>
  removePropertyValue: (character: string, name: string, value: PropertyValue) => void
  removePropertyValues: (character: string, name: string) => void
  addRelationship: (character: string, type: string, other: string) => Promise<boolean>
  removeRelationship: (character: string, type: string, other: string) => void
}

interface CharactersTabProps {
  state: UniverseState
  selected: string
  onSelect: (name: string) => void
  actions: CharacterActions
  busy: boolean
}

export default function CharactersTab({ state, selected, onSelect, actions, busy }: CharactersTabProps) {
  const [newCharacter, setNewCharacter] = useState('')
  const [search, setSearch] = useState('')
  const [groupChoice, setGroupChoice] = useState('')
  const [roleChoice, setRoleChoice] = useState('')
  const [propertyChoice, setPropertyChoice] = useState('')
  const [propertyValue, setPropertyValue] = useState('')
  const [relationshipType, setRelationshipType] = useState('')
  const [relationshipOther, setRelationshipOther] = useState('')

  const character = state.characters.find((item) => item.name === selected)

  const filtered = useMemo(() => {
    const needle = normalizeForSearch(search.trim())
    if (!needle) return state.characters
    return state.characters.filter(
      (item) => normalizeForSearch(pretty(item.name)).includes(needle) || normalizeForSearch(item.name).includes(needle),
    )
  }, [search, state.characters])

  const availableGroups = useMemo(
    () => state.groups.filter((group) => !character?.groups.some((item) => item.name === group.name)),
    [character, state.groups],
  )
  const availableRoles = useMemo(
    () => state.roles.filter((role) => !character?.roles.some((item) => item.name === role.name)),
    [character, state.roles],
  )
  const availableProperties = state.properties
  const chosenProperty = state.properties.find((property) => property.name === propertyChoice)
  const availableOthers = useMemo(
    () =>
      state.characters.filter(
        (item) =>
          item.name !== character?.name &&
          !character?.relationships.some(
            (relationship) => relationship.type === relationshipType && relationship.other === item.name,
          ),
      ),
    [character, relationshipType, state.characters],
  )

  useEffect(() => {
    setGroupChoice(availableGroups[0]?.name ?? '')
  }, [availableGroups])

  useEffect(() => {
    setRoleChoice(availableRoles[0]?.name ?? '')
  }, [availableRoles])

  useEffect(() => {
    setPropertyChoice(availableProperties[0]?.name ?? '')
  }, [availableProperties])

  useEffect(() => {
    setRelationshipType(state.relationshipTypes[0]?.name ?? '')
  }, [state.relationshipTypes])

  useEffect(() => {
    setRelationshipOther(availableOthers[0]?.name ?? '')
  }, [availableOthers])

  useEffect(() => {
    setPropertyValue('')
  }, [propertyChoice])

  const submitCharacter = async (event: FormEvent) => {
    event.preventDefault()
    if (!newCharacter.trim()) return
    if (await actions.addCharacter(newCharacter.trim())) setNewCharacter('')
  }

  const renameCharacter = () => {
    if (!character) return
    const next = window.prompt(`Nuevo nombre para "${pretty(character.name)}":`, character.name)
    const clean = next?.trim()
    if (!clean || clean === character.name) return
    void actions.renameCharacter(character.name, clean)
  }

  const submitGroup = async (event: FormEvent) => {
    event.preventDefault()
    if (!character || !groupChoice) return
    await actions.assignGroup(character.name, groupChoice)
  }

  const submitRole = async (event: FormEvent) => {
    event.preventDefault()
    if (!character || !roleChoice) return
    await actions.assignRole(character.name, roleChoice)
  }

  const submitPropertyValue = async (event: FormEvent) => {
    event.preventDefault()
    if (!character || !propertyChoice || !propertyValue.trim()) return
    const value: PropertyValue =
      chosenProperty?.type === 'number' ? Number(propertyValue) : propertyValue.trim()
    if (chosenProperty?.type === 'number' && !Number.isFinite(value as number)) return
    if (await actions.addPropertyValue(character.name, propertyChoice, value)) setPropertyValue('')
  }

  const submitRelationship = async (event: FormEvent) => {
    event.preventDefault()
    if (!character || !relationshipType || !relationshipOther) return
    await actions.addRelationship(character.name, relationshipType, relationshipOther)
  }

  return (
    <div className="grid items-start gap-6 lg:grid-cols-[minmax(0,380px)_minmax(0,1fr)]">
      <Panel title="Personajes" accent="cyan" count={state.characters.length}>
        <form onSubmit={submitCharacter} className="flex flex-wrap items-end gap-2">
          <Field label="Nuevo personaje" className="min-w-[180px] flex-1">
            <TextInput
              value={newCharacter}
              onChange={(event) => setNewCharacter(event.target.value)}
              placeholder="ej.: Monkey D. Luffy"
            />
          </Field>
          <Button tone="cyan" type="submit" disabled={busy || !newCharacter.trim()}>
            <IconPlus className="h-3.5 w-3.5" />
            Añadir
          </Button>
        </form>

        <div className="relative mt-4">
          <IconSearch className="pointer-events-none absolute top-1/2 left-3 h-4 w-4 -translate-y-1/2 text-slate-500" />
          <TextInput
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            placeholder="Filtrar por nombre"
            className="pl-9"
            aria-label="Filtrar personajes"
          />
        </div>

        <div className="mt-4 max-h-[62vh] space-y-2 overflow-y-auto pr-1">
          {filtered.length === 0 ? (
            <Empty>No hay personajes que coincidan.</Empty>
          ) : (
            filtered.map((item) => (
              <CharacterRow
                key={item.name}
                character={item}
                roles={state.roles}
                selected={item.name === selected}
                onSelect={() => onSelect(item.name)}
              />
            ))
          )}
        </div>
      </Panel>

      <Panel
        title={character ? pretty(character.name) : 'Detalle'}
        accent="magenta"
        action={
          character && (
            <div className="flex items-center gap-2">
              <Button tone="cyan" size="sm" disabled={busy} onClick={renameCharacter}>
                <IconPencil className="h-3.5 w-3.5" />
                Renombrar
              </Button>
              <Button
                tone="magenta"
                size="sm"
                disabled={busy}
                onClick={() => {
                  if (window.confirm(`¿Eliminar a "${pretty(character.name)}" con todos sus datos?`)) {
                    actions.removeCharacter(character.name)
                  }
                }}
              >
                Eliminar
              </Button>
            </div>
          )
        }
      >
        {!character ? (
          <div className="py-16 text-center">
            <p className="font-display text-sm tracking-[0.2em] text-slate-500 uppercase">Selecciona un personaje</p>
            <p className="mt-2 text-sm text-slate-600">o agrega uno nuevo para empezar a editarlo.</p>
          </div>
        ) : (
          <div className="space-y-6">
            <section>
              <p className="label mb-2">Grupos</p>
              <div className="flex flex-wrap gap-2">
                {character.groups.length === 0 ? (
                  <span className="text-sm text-slate-500 italic">Sin grupo.</span>
                ) : (
                  character.groups.map((group) => (
                    <Badge
                      key={group.name}
                      tone="cyan"
                      onRemove={() => actions.unassignGroup(character.name, group.name)}
                      removeLabel={`Quitar de ${pretty(group.name)}`}
                    >
                      {pretty(group.name)}
                    </Badge>
                  ))
                )}
              </div>
              {availableGroups.length > 0 && (
                <form onSubmit={submitGroup} className="mt-3 flex flex-wrap items-end gap-2">
                  <Field label="Asignar grupo" className="min-w-[180px] flex-1">
                    <Select value={groupChoice} onChange={(event) => setGroupChoice(event.target.value)}>
                      {availableGroups.map((group) => (
                        <option key={group.name} value={group.name}>
                          {pretty(group.name)}
                        </option>
                      ))}
                    </Select>
                  </Field>
                  <Button tone="cyan" type="submit" disabled={busy || !groupChoice}>
                    Asignar
                  </Button>
                </form>
              )}
            </section>

            <section>
              <p className="label mb-2">Roles</p>
              <div className="flex flex-wrap gap-2">
                {character.roles.length === 0 ? (
                  <span className="text-sm text-slate-500 italic">Sin rol.</span>
                ) : (
                  character.roles.map((role) => {
                    const definition = state.roles.find((item) => item.name === role.name)
                    const principalHere =
                      definition?.principalGroups.some((group) =>
                        character.groups.some((item) => item.name === group),
                      ) ?? false
                    return (
                      <Badge
                        key={role.name}
                        tone={principalHere ? 'amber' : 'magenta'}
                        onRemove={() => actions.unassignRole(character.name, role.name)}
                        removeLabel={`Quitar rol ${pretty(role.name)}`}
                      >
                        {principalHere && <IconStar className="h-2.5 w-2.5 shrink-0" />}
                        {pretty(role.name)}
                      </Badge>
                    )
                  })
                )}
              </div>
              {availableRoles.length > 0 && (
                <form onSubmit={submitRole} className="mt-3 flex flex-wrap items-end gap-2">
                  <Field label="Asignar rol" className="min-w-[180px] flex-1">
                    <Select value={roleChoice} onChange={(event) => setRoleChoice(event.target.value)}>
                      {availableRoles.map((role) => (
                        <option key={role.name} value={role.name}>
                          {pretty(role.name)}
                        </option>
                      ))}
                    </Select>
                  </Field>
                  <Button tone="magenta" type="submit" disabled={busy || !roleChoice}>
                    Asignar
                  </Button>
                </form>
              )}
            </section>

            <section>
              <p className="label mb-2">Propiedades</p>
              <div className="space-y-2">
                {character.properties.length === 0 ? (
                  <span className="text-sm text-slate-500 italic">Sin valores registrados.</span>
                ) : (
                  character.properties.map((property) => (
                    <div
                      key={property.name}
                      className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-slate-800/70 bg-slate-950/40 px-3 py-2"
                    >
                      <span className="text-sm text-slate-300">{pretty(property.name)}</span>
                      <div className="flex flex-wrap items-center justify-end gap-1.5">
                        {property.values.map((value, index) => (
                          <Badge
                            key={`${property.name}-${String(value)}-${index}`}
                            tone={property.type === 'number' ? 'cyan' : 'violet'}
                            onRemove={() => actions.removePropertyValue(character.name, property.name, value)}
                            removeLabel={`Quitar ${valueLabel(value)}`}
                          >
                            {valueLabel(value)}
                          </Badge>
                        ))}
                        <button
                          type="button"
                          onClick={() => {
                            if (
                              window.confirm(
                                `¿Borrar todos los valores de "${pretty(property.name)}" de ${pretty(character.name)}?`,
                              )
                            ) {
                              actions.removePropertyValues(character.name, property.name)
                            }
                          }}
                          aria-label={`Borrar todos los valores de ${pretty(property.name)}`}
                          className="ml-1 rounded p-1 text-slate-600 transition hover:bg-rose-500/10 hover:text-rose-300"
                        >
                          <IconTrash className="h-3.5 w-3.5" />
                        </button>
                      </div>
                    </div>
                  ))
                )}
              </div>

              {availableProperties.length > 0 && (
                <form onSubmit={submitPropertyValue} className="mt-3 flex flex-wrap items-end gap-2">
                  <Field label="Propiedad" className="min-w-[150px] flex-1">
                    <Select value={propertyChoice} onChange={(event) => setPropertyChoice(event.target.value)}>
                      {availableProperties.map((property) => (
                        <option key={property.name} value={property.name}>
                          {pretty(property.name)}
                        </option>
                      ))}
                    </Select>
                  </Field>
                  <Field
                    label={chosenProperty?.type === 'number' ? 'Valor (número)' : 'Valor (texto)'}
                    className="min-w-[150px] flex-1"
                  >
                    <TextInput
                      type={chosenProperty?.type === 'number' ? 'number' : 'text'}
                      value={propertyValue}
                      onChange={(event) => setPropertyValue(event.target.value)}
                      placeholder={chosenProperty?.type === 'number' ? 'ej.: 3000000000' : 'ej.: paramecia'}
                    />
                  </Field>
                  <Button tone="violet" type="submit" disabled={busy || !propertyChoice || !propertyValue.trim()}>
                    <IconPlus className="h-3.5 w-3.5" />
                    Agregar valor
                  </Button>
                </form>
              )}
            </section>

            <section>
              <p className="label mb-2">Relaciones</p>
              <div className="flex flex-wrap gap-2">
                {character.relationships.length === 0 ? (
                  <span className="text-sm text-slate-500 italic">Sin relaciones.</span>
                ) : (
                  character.relationships.map((relationship) => (
                    <Badge
                      key={`${relationship.type}-${relationship.other}`}
                      tone="lime"
                      onRemove={() => actions.removeRelationship(character.name, relationship.type, relationship.other)}
                      removeLabel={`Quitar relación con ${pretty(relationship.other)}`}
                    >
                      {pretty(relationship.type)} · {pretty(relationship.other)}
                    </Badge>
                  ))
                )}
              </div>

              {state.relationshipTypes.length > 0 && (
                <form onSubmit={submitRelationship} className="mt-3 flex flex-wrap items-end gap-2">
                  <Field label="Tipo" className="min-w-[140px] flex-1">
                    <Select
                      value={relationshipType}
                      onChange={(event) => setRelationshipType(event.target.value)}
                    >
                      {state.relationshipTypes.map((type) => (
                        <option key={type.name} value={type.name}>
                          {pretty(type.name)}
                        </option>
                      ))}
                    </Select>
                  </Field>
                  <Field label="Con" className="min-w-[140px] flex-1">
                    <Select
                      value={relationshipOther}
                      onChange={(event) => setRelationshipOther(event.target.value)}
                      disabled={availableOthers.length === 0}
                    >
                      {availableOthers.length === 0 ? (
                        <option value="">Sin personajes disponibles</option>
                      ) : (
                        availableOthers.map((other) => (
                          <option key={other.name} value={other.name}>
                            {pretty(other.name)}
                          </option>
                        ))
                      )}
                    </Select>
                  </Field>
                  <Button
                    tone="lime"
                    type="submit"
                    disabled={busy || !relationshipType || !relationshipOther}
                  >
                    Registrar relación
                  </Button>
                </form>
              )}
            </section>
          </div>
        )}
      </Panel>
    </div>
  )
}

function CharacterRow({
  character,
  roles,
  selected,
  onSelect,
}: {
  character: Character
  roles: UniverseState['roles']
  selected: boolean
  onSelect: () => void
}) {
  return (
    <button
      type="button"
      onClick={onSelect}
      className={`w-full rounded-xl border px-3 py-2.5 text-left transition ${
        selected
          ? 'border-fuchsia-400/70 bg-fuchsia-400/10 shadow-[0_0_26px_-10px_rgba(232,121,249,0.8)]'
          : 'border-slate-800/80 bg-slate-950/40 hover:border-slate-600 hover:bg-slate-900/50'
      }`}
    >
      <span className={`block text-sm font-semibold ${selected ? 'text-fuchsia-100' : 'text-slate-200'}`}>
        {pretty(character.name)}
      </span>
      <span className="mt-1.5 flex flex-wrap gap-1.5">
        {character.groups.map((group) => (
          <Badge key={`g-${group.name}`} tone="cyan" className="!px-2 !py-0.5 !text-[10px]">
            {pretty(group.name)}
          </Badge>
        ))}
        {character.roles.map((role) => {
          const definition = roles.find((item) => item.name === role.name)
          const principalHere =
            definition?.principalGroups.some((group) =>
              character.groups.some((item) => item.name === group),
            ) ?? false
          return (
            <Badge
              key={`r-${role.name}`}
              tone={principalHere ? 'amber' : 'magenta'}
              className="!px-2 !py-0.5 !text-[10px]"
            >
              {principalHere && <IconStar className="h-2.5 w-2.5 shrink-0" />}
              {pretty(role.name)}
            </Badge>
          )
        })}
      </span>
    </button>
  )
}
