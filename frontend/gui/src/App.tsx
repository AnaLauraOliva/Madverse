import { useCallback, useEffect, useState } from 'react'
import Header from './components/Header'
import Tabs from './components/Tabs'
import UniversePanel from './components/UniversePanel'
import SchemaTab, { type SchemaActions } from './components/SchemaTab'
import CharactersTab, { type CharacterActions } from './components/CharactersTab'
import QueriesTab, { type RunQuery } from './components/QueriesTab'
import { Button, Panel, Spinner, ToastStack, type ToastItem } from './components/ui'
import { api } from './lib/api'
import { pretty } from './lib/format'
import type {
  PropertyType,
  PropertyValue,
  QueryPayload,
  TabId,
  UniversesInfo,
  UniverseState,
} from './lib/types'

const EMPTY_UNIVERSES: UniversesInfo = { memory: [], disk: [], active: '' }

export default function App() {
  const [universes, setUniverses] = useState<UniversesInfo>(EMPTY_UNIVERSES)
  const [state, setState] = useState<UniverseState | null>(null)
  const [tab, setTab] = useState<TabId>('schema')
  const [selected, setSelected] = useState('')
  const [dirty, setDirty] = useState(false)
  const [busy, setBusy] = useState(false)
  const [loading, setLoading] = useState(true)
  const [connectionError, setConnectionError] = useState('')
  const [toasts, setToasts] = useState<ToastItem[]>([])

  const pushToast = useCallback((message: string, type: ToastItem['type'] = 'ok') => {
    const id = crypto.randomUUID()
    setToasts((current) => [...current, { id, message, type }])
    window.setTimeout(() => {
      setToasts((current) => current.filter((toast) => toast.id !== id))
    }, 4500)
  }, [])

  const refresh = useCallback(async (keepSelection = true) => {
    const info = await api.universes()
    setUniverses(info)
    setConnectionError('')
    if (info.active) {
      const next = await api.state(info.active)
      setState(next)
      setSelected((previous) =>
        keepSelection && next.characters.some((character) => character.name === previous)
          ? previous
          : (next.characters[0]?.name ?? ''),
      )
    } else {
      setState(null)
      setSelected('')
    }
  }, [])

  useEffect(() => {
    let cancelled = false
    const load = async () => {
      try {
        await refresh()
      } catch (error) {
        if (!cancelled) {
          setConnectionError(error instanceof Error ? error.message : 'No se pudo cargar la aplicación.')
        }
      } finally {
        if (!cancelled) setLoading(false)
      }
    }
    void load()
    return () => {
      cancelled = true
    }
  }, [refresh])

  const run = async (
    action: () => Promise<unknown>,
    options: {
      success?: string
      mutates?: boolean
      refresh?: boolean
      dirtyState?: 'dirty' | 'saved' | 'switch'
    } = {},
  ): Promise<boolean> => {
    const { success, mutates = false, refresh: shouldRefresh = true, dirtyState } = options
    setBusy(true)
    try {
      await action()
      if (success) pushToast(success)
      if (dirtyState === 'dirty' || mutates) setDirty(true)
      if (dirtyState === 'saved' || dirtyState === 'switch') setDirty(false)
      if (shouldRefresh) await refresh()
      return true
    } catch (error) {
      pushToast(error instanceof Error ? error.message : 'Ocurrió un error inesperado.', 'error')
      return false
    } finally {
      setBusy(false)
    }
  }

  const confirmDiscard = () =>
    !dirty || window.confirm('Hay cambios sin guardar. ¿Descartarlos y continuar?')

  const handleCreate = async (name: string) => {
    if (!confirmDiscard()) return
    await run(() => api.createUniverse(name), {
      success: `Universo “${pretty(name)}” creado y activado.`,
      dirtyState: 'switch',
    })
  }

  const handleLoad = async (name: string) => {
    if (!confirmDiscard()) return
    await run(() => api.loadUniverse(name), {
      success: `Universo “${pretty(name)}” cargado.`,
      dirtyState: 'switch',
    })
  }

  const handleActivate = async (name: string) => {
    if (name === universes.active) return
    if (!confirmDiscard()) return
    await run(() => api.activateUniverse(name), {
      success: `“${pretty(name)}” es el universo activo.`,
      dirtyState: 'switch',
    })
  }

  const handleSave = async () => {
    if (!universes.active) return
    await run(() => api.saveUniverse(universes.active), {
      success: 'Universo guardado en disco.',
      dirtyState: 'saved',
    })
  }

  const handleDelete = async (name: string, file: boolean) => {
    await run(() => api.deleteUniverse(name, file), {
      success: `“${pretty(name)}” eliminado.`,
      dirtyState: name === universes.active ? 'switch' : undefined,
    })
  }

  const withActive = (action: (universe: string) => Promise<unknown>, success: string) => {
    if (!state) return Promise.resolve(false)
    return run(() => action(state.name), { success, mutates: true })
  }

  const schemaActions: SchemaActions = {
    addProperty: (name: string, type: PropertyType) =>
      withActive((universe) => api.addProperty(universe, name, type), 'Propiedad añadida.'),
    removeProperty: (name: string) => {
      void withActive((universe) => api.removeProperty(universe, name), 'Propiedad eliminada.')
    },
    addRole: (name: string) => withActive((universe) => api.addRole(universe, name), 'Rol añadido.'),
    removeRole: (name: string) => {
      void withActive((universe) => api.removeRole(universe, name), 'Rol eliminado.')
    },
    renameProperty: (name: string, next: string) =>
      withActive((universe) => api.renameProperty(universe, name, next), 'Propiedad renombrada.'),
    renameRole: (name: string, next: string) =>
      withActive((universe) => api.renameRole(universe, name, next), 'Rol renombrado.'),
    renameGroup: (name: string, next: string) =>
      withActive((universe) => api.renameGroup(universe, name, next), 'Grupo renombrado.'),
    renameRelationshipType: (name: string, next: string) =>
      withActive(
        (universe) => api.renameRelationshipType(universe, name, next),
        'Tipo de relación renombrado.',
      ),
    markPrincipal: (role: string, group: string) =>
      withActive(
        (universe) => api.markPrincipal(universe, role, group),
        'Rol marcado como principal en el grupo.',
      ),
    unmarkPrincipal: (role: string, group: string) => {
      void withActive(
        (universe) => api.unmarkPrincipal(universe, role, group),
        'Principalidad quitada.',
      )
    },
    addGroup: (name: string) => withActive((universe) => api.addGroup(universe, name), 'Grupo añadido.'),
    removeGroup: (name: string) => {
      void withActive((universe) => api.removeGroup(universe, name), 'Grupo eliminado.')
    },
    addRelationshipType: (name: string) =>
      withActive((universe) => api.addRelationshipType(universe, name), 'Tipo de relación añadido.'),
    removeRelationshipType: (name: string) => {
      void withActive(
        (universe) => api.removeRelationshipType(universe, name),
        'Tipo de relación eliminado.',
      )
    },
  }

  const characterActions: CharacterActions = {
    addCharacter: async (name: string) => {
      if (!state) return false
      let created = ''
      const ok = await run(
        async () => {
          const response = await api.addCharacter(state.name, name)
          created = response.name ?? ''
        },
        { success: 'Personaje añadido.', mutates: true },
      )
      if (ok && created) setSelected(created)
      return ok
    },
    removeCharacter: (name: string) => {
      void withActive((universe) => api.removeCharacter(universe, name), 'Personaje eliminado.')
    },
    renameCharacter: async (name: string, next: string) => {
      if (!state) return false
      let renamed = ''
      const ok = await run(
        async () => {
          const response = await api.renameCharacter(state.name, name, next)
          renamed = response.name ?? ''
        },
        { success: 'Personaje renombrado.', mutates: true },
      )
      if (ok) setSelected(renamed || name)
      return ok
    },
    assignGroup: (character: string, group: string) =>
      withActive((universe) => api.assignGroup(universe, character, group), 'Grupo asignado.'),
    unassignGroup: (character: string, group: string) => {
      void withActive((universe) => api.unassignGroup(universe, character, group), 'Grupo quitado.')
    },
    assignRole: (character: string, role: string) =>
      withActive((universe) => api.assignRole(universe, character, role), 'Rol asignado.'),
    unassignRole: (character: string, role: string) => {
      void withActive((universe) => api.unassignRole(universe, character, role), 'Rol quitado.')
    },
    addPropertyValue: (character: string, name: string, value: PropertyValue) =>
      withActive(
        (universe) => api.addPropertyValue(universe, character, name, value),
        'Valor añadido.',
      ),
    removePropertyValue: (character: string, name: string, value: PropertyValue) => {
      void withActive(
        (universe) => api.removePropertyValue(universe, character, name, value),
        'Valor eliminado.',
      )
    },
    removePropertyValues: (character: string, name: string) => {
      void withActive(
        (universe) => api.removePropertyValues(universe, character, name),
        'Valores eliminados.',
      )
    },
    addRelationship: (character: string, type: string, other: string) =>
      withActive(
        (universe) => api.addRelationship(universe, character, type, other),
        'Relación registrada.',
      ),
    removeRelationship: (character: string, type: string, other: string) => {
      void withActive(
        (universe) => api.removeRelationship(universe, character, type, other),
        'Relación eliminada.',
      )
    },
  }

  const runQuery: RunQuery = (payload: QueryPayload) => {
    if (!state) return Promise.reject(new Error('No hay un universo activo.'))
    return api.query(state.name, payload)
  }

  const content = (() => {
    if (loading) {
      return (
        <div className="flex items-center justify-center gap-3 py-24 text-cyan-300">
          <Spinner className="h-5 w-5" />
          <span className="font-display text-xs tracking-[0.25em] uppercase">Cargando motor…</span>
        </div>
      )
    }

    if (connectionError) {
      return (
        <Panel title="Sin conexión con el motor" accent="magenta">
          <p className="text-sm text-slate-300">{connectionError}</p>
          <div className="mt-4 space-y-2 rounded-lg border border-slate-800 bg-slate-950/60 p-4 font-mono text-xs text-slate-400">
            <p>
              <span className="text-cyan-300">$</span> swipl web.pl
            </p>
            <p>
              <span className="text-cyan-300">$</span> cd frontend/gui &amp;&amp; npm run dev
            </p>
          </div>
          <Button
            tone="cyan"
            className="mt-4"
            onClick={() => {
              setLoading(true)
              void (async () => {
                try {
                  await refresh()
                } catch (error) {
                  setConnectionError(
                    error instanceof Error ? error.message : 'No se pudo cargar la aplicación.',
                  )
                } finally {
                  setLoading(false)
                }
              })()
            }}
          >
            Reintentar
          </Button>
        </Panel>
      )
    }

    if (!state) {
      return (
        <Panel title="Sin universo activo" accent="cyan">
          <p className="text-sm text-slate-400">
            Crea un universo nuevo o carga uno existente desde el panel de arriba para empezar a trabajar.
          </p>
        </Panel>
      )
    }

    if (tab === 'schema') return <SchemaTab state={state} actions={schemaActions} busy={busy} />
    if (tab === 'characters') {
      return (
        <CharactersTab
          state={state}
          selected={selected}
          onSelect={setSelected}
          actions={characterActions}
          busy={busy}
        />
      )
    }
    return <QueriesTab state={state} query={runQuery} busy={busy} />
  })()

  return (
    <div className="min-h-screen">
      <div className="mx-auto max-w-[1420px] px-5 py-10 sm:px-8">
        <Header />

        <div className="mt-8 space-y-6">
          <UniversePanel
            universes={universes}
            dirty={dirty}
            busy={busy}
            onActivate={handleActivate}
            onLoad={handleLoad}
            onCreate={handleCreate}
            onSave={handleSave}
            onDelete={handleDelete}
          />

          <div className="flex flex-wrap items-center justify-between gap-3">
            <Tabs active={tab} onChange={setTab} />
            {state && (
              <p className="text-xs text-slate-500">
                Universo activo: <span className="text-slate-300">{pretty(state.name)}</span>
              </p>
            )}
          </div>

          <main className="animate-rise">{content}</main>
        </div>

        <footer className="mt-12 flex flex-wrap items-center justify-between gap-2 border-t border-slate-800/60 pt-5 text-[11px] text-slate-600">
          <span className="font-display tracking-[0.2em] uppercase">Madverse · motor Prolog</span>
        </footer>
      </div>

      <ToastStack
        toasts={toasts}
        onDismiss={(id) => setToasts((current) => current.filter((toast) => toast.id !== id))}
      />
    </div>
  )
}
