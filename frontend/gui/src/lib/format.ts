import type { PropertyValue } from './types'

const numberFormat = new Intl.NumberFormat('es-CO', { maximumFractionDigits: 2 })

export function pretty(id: string | null | undefined): string {
  const text = String(id ?? '').replaceAll('_', ' ').trim()
  if (!text) return ''
  return text.charAt(0).toUpperCase() + text.slice(1)
}

export function isNumber(value: PropertyValue): value is number {
  return typeof value === 'number' && Number.isFinite(value)
}

export function fmtNumber(value: number | string): string {
  const n = typeof value === 'number' ? value : Number(value)
  return Number.isFinite(n) ? numberFormat.format(n) : String(value)
}

export function valueLabel(value: PropertyValue): string {
  return isNumber(value) ? fmtNumber(value) : pretty(value)
}

export function normalizeForSearch(text: string): string {
  return text
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
}
