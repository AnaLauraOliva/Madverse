import type { ButtonHTMLAttributes, InputHTMLAttributes, ReactNode, SelectHTMLAttributes } from 'react'

export type Accent = 'cyan' | 'magenta' | 'lime' | 'violet' | 'amber' | 'slate'

export const ACCENTS: Record<
  Accent,
  { border: string; glow: string; title: string; soft: string; text: string }
> = {
  cyan: {
    border: 'border-cyan-400/30',
    glow: 'shadow-[0_0_44px_-20px_rgba(34,211,238,0.65)]',
    title: 'text-cyan-300',
    soft: 'bg-cyan-400/10',
    text: 'text-cyan-200',
  },
  magenta: {
    border: 'border-fuchsia-400/30',
    glow: 'shadow-[0_0_44px_-20px_rgba(232,121,249,0.6)]',
    title: 'text-fuchsia-300',
    soft: 'bg-fuchsia-400/10',
    text: 'text-fuchsia-200',
  },
  lime: {
    border: 'border-lime-400/30',
    glow: 'shadow-[0_0_44px_-20px_rgba(163,230,53,0.55)]',
    title: 'text-lime-300',
    soft: 'bg-lime-400/10',
    text: 'text-lime-200',
  },
  violet: {
    border: 'border-violet-400/30',
    glow: 'shadow-[0_0_44px_-20px_rgba(167,139,250,0.6)]',
    title: 'text-violet-300',
    soft: 'bg-violet-400/10',
    text: 'text-violet-200',
  },
  amber: {
    border: 'border-amber-400/30',
    glow: 'shadow-[0_0_44px_-20px_rgba(251,191,36,0.55)]',
    title: 'text-amber-300',
    soft: 'bg-amber-400/10',
    text: 'text-amber-200',
  },
  slate: {
    border: 'border-slate-600/40',
    glow: 'shadow-[0_0_44px_-24px_rgba(148,163,184,0.35)]',
    title: 'text-slate-300',
    soft: 'bg-slate-400/10',
    text: 'text-slate-200',
  },
}

const BUTTON_TONES: Record<Accent, string> = {
  cyan: 'border-cyan-400/50 text-cyan-200 hover:border-cyan-300 hover:bg-cyan-400/10 hover:shadow-[0_0_18px_-4px_rgba(34,211,238,0.65)]',
  magenta:
    'border-fuchsia-400/50 text-fuchsia-200 hover:border-fuchsia-300 hover:bg-fuchsia-400/10 hover:shadow-[0_0_18px_-4px_rgba(232,121,249,0.6)]',
  lime: 'border-lime-400/50 text-lime-200 hover:border-lime-300 hover:bg-lime-400/10 hover:shadow-[0_0_18px_-4px_rgba(163,230,53,0.55)]',
  violet:
    'border-violet-400/50 text-violet-200 hover:border-violet-300 hover:bg-violet-400/10 hover:shadow-[0_0_18px_-4px_rgba(167,139,250,0.6)]',
  amber:
    'border-amber-400/50 text-amber-200 hover:border-amber-300 hover:bg-amber-400/10 hover:shadow-[0_0_18px_-4px_rgba(251,191,36,0.55)]',
  slate:
    'border-slate-600/70 text-slate-300 hover:border-slate-400 hover:bg-slate-700/30 hover:text-slate-100',
}

const BADGE_TONES: Record<Accent, string> = {
  cyan: 'border-cyan-400/40 bg-cyan-400/10 text-cyan-200',
  magenta: 'border-fuchsia-400/40 bg-fuchsia-400/10 text-fuchsia-200',
  lime: 'border-lime-400/40 bg-lime-400/10 text-lime-200',
  violet: 'border-violet-400/40 bg-violet-400/10 text-violet-200',
  amber: 'border-amber-400/40 bg-amber-400/10 text-amber-200',
  slate: 'border-slate-600/60 bg-slate-500/10 text-slate-300',
}

export function Panel({
  title,
  accent = 'cyan',
  count,
  action,
  children,
  className = '',
}: {
  title?: string
  accent?: Accent
  count?: number
  action?: ReactNode
  children: ReactNode
  className?: string
}) {
  const a = ACCENTS[accent]
  return (
    <section className={`panel rounded-2xl border ${a.border} ${a.glow} ${className}`}>
      {(title || action) && (
        <header className="flex items-center justify-between gap-3 px-5 pt-4 pb-3">
          <div className="flex items-center gap-3">
            {title && (
              <h2 className={`font-display text-sm font-semibold tracking-[0.22em] uppercase ${a.title}`}>
                {title}
              </h2>
            )}
            {count !== undefined && (
              <span
                className={`rounded-full border px-2 py-0.5 font-display text-[11px] font-semibold ${a.border} ${a.text}`}
              >
                {count}
              </span>
            )}
          </div>
          {action}
        </header>
      )}
      <div className="px-5 pb-5">{children}</div>
    </section>
  )
}

export function Badge({
  tone = 'slate',
  children,
  onRemove,
  removeLabel,
  className = '',
}: {
  tone?: Accent
  children: ReactNode
  onRemove?: () => void
  removeLabel?: string
  className?: string
}) {
  return (
    <span
      className={`inline-flex max-w-full items-center gap-1.5 rounded-full border px-2.5 py-1 text-[11px] font-medium ${BADGE_TONES[tone]} ${className}`}
    >
      <span className="truncate">{children}</span>
      {onRemove && (
        <button
          type="button"
          onClick={onRemove}
          aria-label={removeLabel ?? 'Quitar'}
          className="-mr-1 grid h-4 w-4 shrink-0 place-items-center rounded-full text-current/70 transition hover:bg-white/10 hover:text-white"
        >
          <IconX className="h-3 w-3" />
        </button>
      )}
    </span>
  )
}

export function Button({
  tone = 'cyan',
  size = 'md',
  className = '',
  children,
  ...props
}: ButtonHTMLAttributes<HTMLButtonElement> & { tone?: Accent; size?: 'sm' | 'md' }) {
  const sizes = size === 'sm' ? 'px-2.5 py-1.5 text-[10px]' : 'px-3.5 py-2 text-[11px]'
  return (
    <button
      type="button"
      {...props}
      className={`inline-flex items-center justify-center gap-2 rounded-lg border font-display font-semibold tracking-[0.14em] uppercase transition disabled:cursor-not-allowed disabled:opacity-40 ${BUTTON_TONES[tone]} ${sizes} ${className}`}
    >
      {children}
    </button>
  )
}

export function TextInput({ className = '', ...props }: InputHTMLAttributes<HTMLInputElement>) {
  return <input {...props} className={`field ${className}`} />
}

export function Select({ className = '', children, ...props }: SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <select {...props} className={`field ${className}`}>
      {children}
    </select>
  )
}

export function Field({
  label,
  hint,
  children,
  className = '',
}: {
  label: string
  hint?: string
  children: ReactNode
  className?: string
}) {
  return (
    <label className={`block space-y-1.5 ${className}`}>
      <span className="label block">{label}</span>
      {children}
      {hint && <span className="block text-[11px] text-slate-500">{hint}</span>}
    </label>
  )
}

export function Empty({ children }: { children: ReactNode }) {
  return <p className="py-3 text-sm text-slate-500 italic">{children}</p>
}

export function Spinner({ className = '' }: { className?: string }) {
  return (
    <span
      className={`inline-block h-4 w-4 animate-spin rounded-full border-2 border-current border-t-transparent ${className}`}
      aria-hidden
    />
  )
}

export interface ToastItem {
  id: string
  message: string
  type: 'ok' | 'error'
}

export function ToastStack({ toasts, onDismiss }: { toasts: ToastItem[]; onDismiss: (id: string) => void }) {
  return (
    <div className="pointer-events-none fixed top-5 right-5 z-50 flex w-[min(92vw,380px)] flex-col gap-2">
      {toasts.map((toast) => (
        <div
          key={toast.id}
          className={`animate-toast pointer-events-auto flex items-start gap-3 rounded-xl border px-4 py-3 text-sm shadow-2xl backdrop-blur-md ${
            toast.type === 'error'
              ? 'border-rose-400/40 bg-rose-950/80 text-rose-100'
              : 'border-lime-400/40 bg-slate-950/85 text-lime-100'
          }`}
        >
          {toast.type === 'error' ? (
            <IconAlert className="mt-0.5 h-4 w-4 shrink-0 text-rose-300" />
          ) : (
            <IconCheck className="mt-0.5 h-4 w-4 shrink-0 text-lime-300" />
          )}
          <span className="flex-1 leading-snug">{toast.message}</span>
          <button
            type="button"
            onClick={() => onDismiss(toast.id)}
            className="rounded p-0.5 text-current/60 transition hover:text-current"
            aria-label="Cerrar aviso"
          >
            <IconX className="h-3.5 w-3.5" />
          </button>
        </div>
      ))}
    </div>
  )
}

export function IconX({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="2" className={className} aria-hidden>
      <path d="M5 5l10 10M15 5L5 15" strokeLinecap="round" />
    </svg>
  )
}

export function IconPlus({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="2" className={className} aria-hidden>
      <path d="M10 4v12M4 10h12" strokeLinecap="round" />
    </svg>
  )
}

export function IconPencil({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.7" className={className} aria-hidden>
      <path d="M13.2 3.3a1.6 1.6 0 012.3 0l1.2 1.2a1.6 1.6 0 010 2.3l-8.9 8.9-4.1 1 1-4.1 8.5-9.3z" strokeLinecap="round" strokeLinejoin="round" />
      <path d="M11.8 4.8l3.4 3.4" strokeLinecap="round" />
    </svg>
  )
}

export function IconTrash({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.6" className={className} aria-hidden>
      <path d="M3.5 5.5h13M8 5.5V4a1 1 0 011-1h2a1 1 0 011 1v1.5M5.5 5.5l.8 10a1 1 0 001 .9h5.4a1 1 0 001-.9l.8-10" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function IconSearch({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.8" className={className} aria-hidden>
      <circle cx="9" cy="9" r="5.25" />
      <path d="M13 13l3.5 3.5" strokeLinecap="round" />
    </svg>
  )
}

export function IconStar({ className = 'h-3 w-3' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="currentColor" className={className} aria-hidden>
      <path d="M10 1.8l2.47 5.01 5.53.8-4 3.9.94 5.5L10 14.4l-4.94 2.6.94-5.5-4-3.9 5.53-.8L10 1.8z" />
    </svg>
  )
}

export function IconCheck({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="2" className={className} aria-hidden>
      <path d="M4 10.5l4 4 8-9" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  )
}

export function IconAlert({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg viewBox="0 0 20 20" fill="none" stroke="currentColor" strokeWidth="1.8" className={className} aria-hidden>
      <path d="M10 3.2l7 12.3H3L10 3.2z" strokeLinejoin="round" />
      <path d="M10 8v3.4M10 13.6v.1" strokeLinecap="round" />
    </svg>
  )
}
