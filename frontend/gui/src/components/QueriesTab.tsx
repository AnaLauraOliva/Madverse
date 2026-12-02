import { useCallback, useEffect, useRef, useState } from 'react'
import type {
  BelongsResult,
  ConflictsResult,
  CountResult,
  PropertyValue,
  QueryPayload,
  QueryResult,
  RankingResult,
  RolesResult,
  SharedResult,
  TotalResult,
  UniverseState,
} from '../lib/types'
import { fmtNumber, pretty, valueLabel } from '../lib/format'
import { Badge, Button, Field, Panel, Select, Spinner, TextInput, type Accent } from './ui'

export type RunQuery = (payload: QueryPayload) => Promise<QueryResult>

function useQuery<T>(runQuery: RunQuery) {
  const [data, setData] = useState<T | null>(null)
  const [error, setError] = useState('')
  const [loading, setLoading] = useState(false)
  const runId = useRef(0)

  const run = async (payload: QueryPayload) => {
    const id = ++runId.current
    setLoading(true)
    setError('')
    try {
      const result = (await runQuery(payload)) as T
      if (runId.current === id) setData(result)
    } catch (err) {
      if (runId.current === id) {
        setData(null)
        setError(err instanceof Error ? err.message : 'Error inesperado.')
      }
    } finally {
      if (runId.current === id) setLoading(false)
    }
  }

  // Descarta la respuesta actual (y cualquier petición en vuelo) cuando las
  // entradas de la consulta cambian, para no mostrar un resultado obsoleto
  // con los nombres nuevos.
  const reset = useCallback(() => {
    runId.current += 1
    setData(null)
    setError('')
    setLoading(false)
  }, [])

  return { data, error, loading, run, reset }
}

function pick(value: string, options: string[]): string {
  return options.includes(value) ? value : (options[0] ?? '')
}

function QueryError({ message }: { message: string }) {
  return <p className="mt-3 text-sm text-rose-300">{message}</p>
}

function ResultLabel({ children }: { children: string }) {
  return <p className="mt-4 text-sm text-slate-400">{children}</p>
}

function QueryButton({
  tone,
  loading,
  disabled,
  onClick,
  children,
}: {
  tone: Accent
  loading: boolean
  disabled: boolean
  onClick: () => void
  children: string
}) {
  return (
    <Button tone={tone} onClick={onClick} disabled={disabled || loading} className="mt-4">
      {loading && <Spinner className="h-3 w-3" />}
      {children}
    </Button>
  )
}

export default function QueriesTab({
  state,
  query,
  busy,
}: {
  state: UniverseState
  query: RunQuery
  busy: boolean
}) {
  return (
    <div className="grid gap-6 lg:grid-cols-2">
      <BelongsQuery state={state} query={query} busy={busy} />
      <TotalQuery state={state} query={query} busy={busy} />
      <SharedQuery state={state} query={query} busy={busy} />
      <RolesQuery state={state} query={query} busy={busy} />
      <RankingQuery state={state} query={query} busy={busy} className="lg:row-span-2" />
      <CountQuery state={state} query={query} busy={busy} />
      <ConflictsQuery state={state} query={query} busy={busy} />
    </div>
  )
}

function BelongsQuery({ state, query, busy }: QueryCardProps) {
  const characters = state.characters.map((item) => item.name)
  const groups = state.groups.map((item) => item.name)
  const [character, setCharacter] = useState('')
  const [group, setGroup] = useState('')
  const { data, error, loading, run, reset } = useQuery<BelongsResult>(query)
  const characterValue = pick(character, characters)
  const groupValue = pick(group, groups)

  useEffect(() => {
    reset()
  }, [reset, characterValue, groupValue])

  return (
    <Panel title="1 · Pertenencia" accent="cyan">
      <p className="text-sm text-slate-400">¿Un personaje pertenece a un grupo?</p>
      <div className="mt-4 grid gap-3 sm:grid-cols-2">
        <Field label="Personaje">
          <Select value={characterValue} onChange={(event) => setCharacter(event.target.value)}>
            {characters.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Grupo">
          <Select value={groupValue} onChange={(event) => setGroup(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="cyan"
        loading={loading}
        disabled={busy || !characterValue || !groupValue}
        onClick={() => void run({ type: 'belongs', character: characterValue, group: groupValue })}
      >
        Consultar
      </QueryButton>
      {error && <QueryError message={error} />}
      {data && (
        <p className={`mt-4 text-sm font-medium ${data.result ? 'text-lime-300' : 'text-slate-400'}`}>
          {data.result
            ? `Sí: ${pretty(characterValue)} pertenece a ${pretty(groupValue)}.`
            : `No: ${pretty(characterValue)} no pertenece a ${pretty(groupValue)}.`}
        </p>
      )}
    </Panel>
  )
}

function TotalQuery({ state, query, busy }: QueryCardProps) {
  const groups = state.groups.map((item) => item.name)
  const numeric = state.properties.filter((item) => item.type === 'number').map((item) => item.name)
  const [group, setGroup] = useState('')
  const [property, setProperty] = useState('')
  const { data, error, loading, run, reset } = useQuery<TotalResult>(query)
  const groupValue = pick(group, groups)
  const propertyValue = pick(property, numeric)

  useEffect(() => {
    reset()
  }, [reset, groupValue, propertyValue])

  return (
    <Panel title="2 · Total de un grupo" accent="violet">
      <p className="text-sm text-slate-400">Suma de una propiedad numérica entre los miembros de un grupo.</p>
      <div className="mt-4 grid gap-3 sm:grid-cols-2">
        <Field label="Grupo">
          <Select value={groupValue} onChange={(event) => setGroup(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Propiedad">
          <Select value={propertyValue} onChange={(event) => setProperty(event.target.value)}>
            {numeric.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="violet"
        loading={loading}
        disabled={busy || !groupValue || !propertyValue}
        onClick={() => void run({ type: 'total', group: groupValue, property: propertyValue })}
      >
        Calcular
      </QueryButton>
      {error && <QueryError message={error} />}
      {data && (
        <p className="mt-4 font-display text-3xl font-bold tracking-tight text-violet-300">
          {fmtNumber(data.total)}
        </p>
      )}
      {!data && !error && numeric.length === 0 && <ResultLabel>No hay propiedades numéricas definidas.</ResultLabel>}
    </Panel>
  )
}

function SharedQuery({ state, query, busy }: QueryCardProps) {
  const characters = state.characters.map((item) => item.name)
  const properties = state.properties.map((item) => item.name)
  const [a, setA] = useState('')
  const [b, setB] = useState('')
  const [property, setProperty] = useState('')
  const { data, error, loading, run, reset } = useQuery<SharedResult>(query)
  const aValue = pick(a, characters)
  const bValue = pick(b, characters.filter((name) => name !== aValue))
  const propertyValue = pick(property, properties)

  useEffect(() => {
    reset()
  }, [reset, aValue, bValue, propertyValue])

  return (
    <Panel title="3 · Valores compartidos" accent="magenta">
      <p className="text-sm text-slate-400">¿Dos personajes comparten valor en una propiedad?</p>
      <div className="mt-4 grid gap-3 sm:grid-cols-3">
        <Field label="Personaje A">
          <Select value={aValue} onChange={(event) => setA(event.target.value)}>
            {characters.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Personaje B">
          <Select value={bValue} onChange={(event) => setB(event.target.value)}>
            {characters
              .filter((name) => name !== aValue)
              .map((name) => (
                <option key={name} value={name}>
                  {pretty(name)}
                </option>
              ))}
          </Select>
        </Field>
        <Field label="Propiedad">
          <Select value={propertyValue} onChange={(event) => setProperty(event.target.value)}>
            {properties.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="magenta"
        loading={loading}
        disabled={busy || !aValue || !bValue || !propertyValue}
        onClick={() => void run({ type: 'shared', a: aValue, b: bValue, property: propertyValue })}
      >
        Comparar
      </QueryButton>
      {error && <QueryError message={error} />}
      {data &&
        (data.values.length === 0 ? (
          <p className="mt-4 text-sm text-slate-400">
            No comparten ningún valor de “{pretty(propertyValue)}”.
          </p>
        ) : (
          <div className="mt-4 flex flex-wrap gap-2">
            {data.values.map((value) => (
              <Badge key={String(value)} tone="magenta">
                {valueLabel(value)}
              </Badge>
            ))}
          </div>
        ))}
    </Panel>
  )
}

function RolesQuery({ state, query, busy }: QueryCardProps) {
  const groups = state.groups.map((item) => item.name)
  const [group, setGroup] = useState('')
  const { data, error, loading, run, reset } = useQuery<RolesResult>(query)
  const groupValue = pick(group, groups)

  useEffect(() => {
    reset()
  }, [reset, groupValue])

  return (
    <Panel title="4 · Roles principales" accent="amber">
      <p className="text-sm text-slate-400">¿Están cubiertos los roles principales de un grupo?</p>
      <div className="mt-4">
        <Field label="Grupo">
          <Select value={groupValue} onChange={(event) => setGroup(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="amber"
        loading={loading}
        disabled={busy || !groupValue}
        onClick={() => void run({ type: 'roles', group: groupValue })}
      >
        Revisar
      </QueryButton>
      {error && <QueryError message={error} />}
      {data &&
        (data.principal.length === 0 ? (
          <p className="mt-4 text-sm text-slate-400">Este grupo no tiene roles principales definidos.</p>
        ) : data.missing.length === 0 ? (
          <p className="mt-4 text-sm font-medium text-lime-300">Todos los roles principales están cubiertos.</p>
        ) : (
          <div className="mt-4">
            <p className="text-sm font-semibold text-fuchsia-300">Faltan roles</p>
            <div className="mt-2 flex flex-wrap gap-2">
              {data.missing.map((role) => (
                <Badge key={role} tone="magenta">
                  {pretty(role)}
                </Badge>
              ))}
            </div>
          </div>
        ))}
    </Panel>
  )
}

function RankingQuery({ state, query, busy, className = '' }: QueryCardProps & { className?: string }) {
  const numeric = state.properties.filter((item) => item.type === 'number').map((item) => item.name)
  const [property, setProperty] = useState('')
  const { data, error, loading, run, reset } = useQuery<RankingResult>(query)
  const propertyValue = pick(property, numeric)
  const max = data ? Math.max(...data.ranking.map((entry) => entry.value), 1) : 1

  useEffect(() => {
    reset()
  }, [reset, propertyValue])

  return (
    <Panel title="5 · Ranking" accent="violet" className={className}>
      <p className="text-sm text-slate-400">Personajes ordenados de mayor a menor por una propiedad numérica.</p>
      <div className="mt-4">
        <Field label="Propiedad">
          <Select value={propertyValue} onChange={(event) => setProperty(event.target.value)}>
            {numeric.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="violet"
        loading={loading}
        disabled={busy || !propertyValue}
        onClick={() => void run({ type: 'ranking', property: propertyValue })}
      >
        Ver ranking
      </QueryButton>
      {error && <QueryError message={error} />}
      {data &&
        (data.ranking.length === 0 ? (
          <ResultLabel>Ningún personaje tiene valores en esa propiedad.</ResultLabel>
        ) : (
          <ol className="mt-4 space-y-3">
            {data.ranking.map((entry, index) => {
              const width = Math.max(2, Math.round((entry.value / max) * 100))
              return (
                <li key={entry.character}>
                  <div className="flex items-baseline justify-between gap-3">
                    <span
                      className={`text-sm font-semibold ${
                        index === 0 ? 'text-amber-300' : 'text-slate-200'
                      }`}
                    >
                      {index + 1}. {pretty(entry.character)}
                    </span>
                    <span className="font-display text-xs text-slate-400">{fmtNumber(entry.value)}</span>
                  </div>
                  <div className="mt-1.5 h-1.5 overflow-hidden rounded-full bg-slate-800/80">
                    <div
                      className="h-full rounded-full bg-gradient-to-r from-violet-400 to-cyan-300"
                      style={{ width: `${width}%` }}
                    />
                  </div>
                </li>
              )
            })}
          </ol>
        ))}
      {!data && !error && numeric.length === 0 && (
        <ResultLabel>No hay propiedades numéricas definidas.</ResultLabel>
      )}
    </Panel>
  )
}

function CountQuery({ state, query, busy }: QueryCardProps) {
  const groups = state.groups.map((item) => item.name)
  const properties = state.properties
  const [group, setGroup] = useState('')
  const [property, setProperty] = useState('')
  const [value, setValue] = useState('')
  const { data, error, loading, run, reset } = useQuery<CountResult>(query)
  const groupValue = pick(group, groups)
  const propertyValue = pick(
    property,
    properties.map((item) => item.name),
  )
  const definition = properties.find((item) => item.name === propertyValue)

  useEffect(() => {
    reset()
  }, [reset, groupValue, propertyValue, value])

  const submit = () => {
    if (!groupValue || !propertyValue || !value.trim()) return
    const parsed: PropertyValue = definition?.type === 'number' ? Number(value) : value.trim()
    if (definition?.type === 'number' && !Number.isFinite(parsed as number)) return
    void run({ type: 'count', group: groupValue, property: propertyValue, value: parsed })
  }

  return (
    <Panel title="6 · Contar miembros" accent="lime">
      <p className="text-sm text-slate-400">
        ¿Cuántos miembros de un grupo tienen cierto valor? (por ejemplo, cierto tipo de haki)
      </p>
      <div className="mt-4 grid gap-3 sm:grid-cols-3">
        <Field label="Grupo">
          <Select value={groupValue} onChange={(event) => setGroup(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Propiedad">
          <Select value={propertyValue} onChange={(event) => setProperty(event.target.value)}>
            {properties.map((item) => (
              <option key={item.name} value={item.name}>
                {pretty(item.name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Valor">
          <TextInput
            type={definition?.type === 'number' ? 'number' : 'text'}
            value={value}
            onChange={(event) => setValue(event.target.value)}
            placeholder={definition?.type === 'number' ? 'ej.: 1000' : 'ej.: armadura'}
          />
        </Field>
      </div>
      <QueryButton
        tone="lime"
        loading={loading}
        disabled={busy || !groupValue || !propertyValue || !value.trim()}
        onClick={submit}
      >
        Contar
      </QueryButton>
      {error && <QueryError message={error} />}
      {data && (
        <div className="mt-4">
          <p className="font-display text-3xl font-bold text-lime-300">{data.count}</p>
          <div className="mt-2 flex flex-wrap gap-2">
            {data.members.length === 0 ? (
              <span className="text-sm text-slate-400 italic">Ningún miembro cumple el valor.</span>
            ) : (
              data.members.map((member) => (
                <Badge key={member} tone="lime">
                  {pretty(member)}
                </Badge>
              ))
            )}
          </div>
        </div>
      )}
    </Panel>
  )
}

function ConflictsQuery({ state, query, busy }: QueryCardProps) {
  const types = state.relationshipTypes.map((item) => item.name)
  const groups = state.groups.map((item) => item.name)
  const [type, setType] = useState('')
  const [groupA, setGroupA] = useState('')
  const [groupB, setGroupB] = useState('')
  const { data, error, loading, run, reset } = useQuery<ConflictsResult>(query)
  const typeValue = pick(type, types)
  const groupAValue = pick(groupA, groups)
  const groupBValue = pick(groupB, groups)

  useEffect(() => {
    reset()
  }, [reset, typeValue, groupAValue, groupBValue])

  return (
    <Panel title="7 · Conflictos entre grupos" accent="magenta">
      <p className="text-sm text-slate-400">Pares de personajes de dos grupos unidos por un tipo de relación.</p>
      <div className="mt-4 grid gap-3 sm:grid-cols-3">
        <Field label="Tipo de relación">
          <Select value={typeValue} onChange={(event) => setType(event.target.value)}>
            {types.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Primer grupo">
          <Select value={groupAValue} onChange={(event) => setGroupA(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
        <Field label="Segundo grupo">
          <Select value={groupBValue} onChange={(event) => setGroupB(event.target.value)}>
            {groups.map((name) => (
              <option key={name} value={name}>
                {pretty(name)}
              </option>
            ))}
          </Select>
        </Field>
      </div>
      <QueryButton
        tone="magenta"
        loading={loading}
        disabled={busy || !typeValue || !groupAValue || !groupBValue}
        onClick={() =>
          void run({ type: 'relationships', relationship: typeValue, groupA: groupAValue, groupB: groupBValue })
        }
      >
        Buscar
      </QueryButton>
      {error && <QueryError message={error} />}
      {data &&
        (data.pairs.length === 0 ? (
          <ResultLabel>No hay relaciones de ese tipo entre esos grupos.</ResultLabel>
        ) : (
          <ul className="mt-4 space-y-2">
            {data.pairs.map((pair, index) => (
              <li
                key={`${pair.a}-${pair.b}-${index}`}
                className="flex items-center justify-center gap-3 rounded-lg border border-fuchsia-400/25 bg-fuchsia-400/5 px-3 py-2 text-sm"
              >
                <span className="font-medium text-cyan-200">{pretty(pair.a)}</span>
                <span className="text-fuchsia-400">×</span>
                <span className="font-medium text-fuchsia-200">{pretty(pair.b)}</span>
              </li>
            ))}
          </ul>
        ))}
      {!data && !error && (types.length === 0 || groups.length === 0) && (
        <ResultLabel>Define tipos de relación y grupos para consultar conflictos.</ResultLabel>
      )}
    </Panel>
  )
}

interface QueryCardProps {
  state: UniverseState
  query: RunQuery
  busy: boolean
}
