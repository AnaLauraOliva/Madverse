import { useState, type FormEvent } from 'react'
import type { UniversesInfo } from '../lib/types'
import { pretty } from '../lib/format'
import {
  Badge,
  Button,
  IconCheck,
  IconPlus,
  IconTrash,
  Panel,
  Spinner,
  TextInput,
} from './ui'

interface UniversePanelProps {
  universes: UniversesInfo
  dirty: boolean
  busy: boolean
  onActivate: (name: string) => void
  onLoad: (name: string) => void
  onCreate: (name: string) => void
  onSave: () => void
  onDelete: (name: string, file: boolean) => void
}

export default function UniversePanel({
  universes,
  dirty,
  busy,
  onActivate,
  onLoad,
  onCreate,
  onSave,
  onDelete,
}: UniversePanelProps) {
  const [newName, setNewName] = useState('')
  const { memory, disk, active } = universes

  const submit = (event: FormEvent) => {
    event.preventDefault()
    const name = newName.trim()
    if (!name) return
    onCreate(name)
    setNewName('')
  }

  const confirmDelete = (name: string) => {
    const onDisk = disk.includes(name)
    const message = onDisk
      ? `¿Eliminar "${pretty(name)}" de la memoria y borrar su archivo para siempre?`
      : `¿Quitar "${pretty(name)}" de la memoria? Los cambios sin guardar se perderán.`
    if (window.confirm(message)) onDelete(name, onDisk)
  }

  return (
    <Panel
      title="Universos"
      accent="cyan"
      className="animate-rise"
      action={
        dirty ? (
          <div className="flex items-center gap-2">
            <span className="rounded-full border border-amber-400/40 bg-amber-400/10 px-2.5 py-1 font-display text-[10px] font-semibold tracking-wider text-amber-200 uppercase">
              Cambios sin guardar
            </span>
            <Button tone="lime" size="sm" onClick={onSave} disabled={busy}>
              {busy ? <Spinner className="h-3 w-3" /> : <IconCheck className="h-3 w-3" />}
              Guardar
            </Button>
          </div>
        ) : (
          <span className="inline-flex items-center gap-1.5 rounded-full border border-lime-400/40 bg-lime-400/10 px-2.5 py-1 font-display text-[10px] font-semibold tracking-wider text-lime-200 uppercase">
            <IconCheck className="h-3 w-3" />
            Todo guardado
          </span>
        )
      }
    >
      <div className="grid gap-6 lg:grid-cols-[1fr_1.05fr_1.15fr]">
        <div>
          <p className="label mb-2.5">En memoria</p>
          {memory.length === 0 ? (
            <p className="text-sm text-slate-500 italic">Ningún universo cargado.</p>
          ) : (
            <div className="flex flex-wrap gap-2">
              {memory.map((name) => {
                const isActive = name === active
                return (
                  <button
                    key={name}
                    type="button"
                    onClick={() => onActivate(name)}
                    disabled={busy || isActive}
                    title={isActive ? 'Universo activo' : 'Activar este universo'}
                    className={`rounded-full border px-3 py-1.5 text-xs font-medium transition ${
                      isActive
                        ? 'border-cyan-300 bg-cyan-400/10 text-cyan-100 shadow-[0_0_18px_-4px_rgba(34,211,238,0.9)]'
                        : 'border-slate-600/80 text-slate-300 hover:border-cyan-400/60 hover:text-cyan-200'
                    }`}
                  >
                    {pretty(name)}
                  </button>
                )
              })}
            </div>
          )}
        </div>

        <div>
          <p className="label mb-2.5">En disco</p>
          {disk.length === 0 ? (
            <p className="text-sm text-slate-500 italic">No hay archivos guardados.</p>
          ) : (
            <ul className="space-y-2">
              {disk.map((name) => {
                const loaded = memory.includes(name)
                return (
                  <li key={name} className="flex items-center justify-between gap-2">
                    <div className="flex min-w-0 items-center gap-2">
                      <span className="truncate text-sm text-slate-200">{pretty(name)}</span>
                      {loaded && (
                        <Badge tone="lime" className="shrink-0">
                          cargado
                        </Badge>
                      )}
                    </div>
                    <div className="flex shrink-0 items-center gap-1.5">
                      <Button
                        tone={loaded ? 'violet' : 'cyan'}
                        size="sm"
                        disabled={busy}
                        onClick={() => onLoad(name)}
                      >
                        {loaded ? 'Recargar' : 'Cargar'}
                      </Button>
                      <button
                        type="button"
                        onClick={() => confirmDelete(name)}
                        disabled={busy}
                        aria-label={`Eliminar ${pretty(name)}`}
                        className="rounded-md p-1.5 text-slate-500 transition hover:bg-rose-500/10 hover:text-rose-300 disabled:opacity-40"
                      >
                        <IconTrash className="h-3.5 w-3.5" />
                      </button>
                    </div>
                  </li>
                )
              })}
            </ul>
          )}
        </div>

        <form onSubmit={submit}>
          <p className="label mb-2.5">Nuevo universo</p>
          <div className="space-y-2">
            <TextInput
              value={newName}
              onChange={(event) => setNewName(event.target.value)}
              placeholder="ej.: Harry Potter"
              aria-label="Nombre del nuevo universo"
            />
            <Button tone="magenta" type="submit" disabled={busy || !newName.trim()}>
              <IconPlus className="h-3.5 w-3.5" />
              Crear
            </Button>
          </div>
          <p className="mt-2 text-[11px] text-slate-500">
            Los nombres se guardan en minúsculas y con guiones bajos.
          </p>
        </form>
      </div>
    </Panel>
  )
}
