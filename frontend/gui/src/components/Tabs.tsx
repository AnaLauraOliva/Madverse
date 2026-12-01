import type { TabId } from '../lib/types'

const TABS: { id: TabId; label: string }[] = [
  { id: 'schema', label: 'Esquema' },
  { id: 'characters', label: 'Personajes' },
  { id: 'queries', label: 'Consultas' },
]

export default function Tabs({ active, onChange }: { active: TabId; onChange: (tab: TabId) => void }) {
  return (
    <nav className="flex flex-wrap gap-3" aria-label="Secciones">
      {TABS.map((tab) => {
        const selected = tab.id === active
        return (
          <button
            key={tab.id}
            type="button"
            onClick={() => onChange(tab.id)}
            aria-current={selected ? 'page' : undefined}
            className={`rounded-lg border px-4 py-2 font-display text-[11px] font-semibold tracking-[0.22em] uppercase transition ${
              selected
                ? 'border-cyan-300/80 bg-cyan-400/10 text-cyan-100 shadow-[0_0_24px_-8px_rgba(34,211,238,0.8)]'
                : 'border-slate-700/70 bg-slate-950/40 text-slate-400 hover:border-slate-500 hover:text-slate-200'
            }`}
          >
            {tab.label}
          </button>
        )
      })}
    </nav>
  )
}
