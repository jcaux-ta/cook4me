import { useMemo, useState } from 'react'
import { normalize } from '../lib/parser'
import type { Ingredient } from '../lib/types'

/** Produits du catalogue dont le nom (ou un mot du nom) commence par ce qu'on tape. */
export function suggestProducts(query: string, catalogue: Ingredient[], max = 8): Ingredient[] {
  const q = normalize(query).trim()
  if (!q) return []
  const scored: { ing: Ingredient; score: number }[] = []
  for (const ing of catalogue) {
    const names = [ing.name, ing.plural_name ?? ''].filter(Boolean).map(normalize)
    let score = 0
    for (const n of names) {
      if (n.startsWith(q)) score = Math.max(score, 3)
      else if (n.split(/[\s'’-]+/).some((w) => w.startsWith(q))) score = Math.max(score, 2)
    }
    if (score) scored.push({ ing, score })
  }
  return scored.sort((a, b) => b.score - a.score || a.ing.name.localeCompare(b.ing.name, 'fr')).slice(0, max).map((s) => s.ing)
}

export interface Suggestion { value: string; label: string; hint?: string }

/** Options dont le libellé (ou un de ses mots) commence par ce qu'on tape. */
export function suggest(query: string, options: Suggestion[], max = 8): Suggestion[] {
  const q = normalize(query).trim()
  if (!q) return options.slice(0, max)
  const scored: { o: Suggestion; score: number }[] = []
  for (const o of options) {
    const n = normalize(o.label)
    const score = n.startsWith(q) ? 3 : n.split(' ').some((w) => w.startsWith(q)) ? 2 : 0
    if (score) scored.push({ o, score })
  }
  return scored.sort((a, b) => b.score - a.score || a.o.label.localeCompare(b.o.label, 'fr')).slice(0, max).map((s) => s.o)
}

interface SuggestProps {
  value: string
  onChange: (v: string) => void
  /** liste calculée à partir de ce qui est tapé */
  suggestions: Suggestion[]
  onPick?: (s: Suggestion) => void
  placeholder?: string
  /** montrer la liste dès qu'on touche le champ, même vide */
  showOnFocus?: boolean
}

/** Champ texte avec une liste de propositions qui s'affine pendant la saisie (fonctionne aussi sur iPhone). */
export function SuggestInput({ value, onChange, suggestions, onPick, placeholder, showOnFocus }: SuggestProps) {
  const [open, setOpen] = useState(false)
  const exact = suggestions.length === 1 && normalize(suggestions[0].label) === normalize(value)
  const visible = open && suggestions.length > 0 && !exact && (showOnFocus || value.trim() !== '')
  return (
    <div className="product-input">
      <input
        value={value}
        placeholder={placeholder}
        autoComplete="off"
        onChange={(e) => { onChange(e.target.value); setOpen(true) }}
        onFocus={() => setOpen(true)}
        onBlur={() => setTimeout(() => setOpen(false), 150)}
      />
      {visible && (
        <ul className="suggestions" role="listbox">
          {suggestions.map((o) => (
            <li key={o.value} role="option" aria-selected={false}
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => { onChange(o.label); onPick?.(o); setOpen(false) }}>
              {o.label}{o.hint && <small className="muted"> · {o.hint}</small>}
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

interface Props {
  value: string
  onChange: (v: string) => void
  catalogue: Ingredient[]
  placeholder?: string
  /** produit choisi dans la liste */
  onPick?: (ing: Ingredient) => void
}

export function ProductInput({ value, onChange, catalogue, placeholder, onPick }: Props) {
  const list = useMemo(() => suggestProducts(value, catalogue).map((i) => ({ value: i.id, label: i.name, hint: i.aisle })), [value, catalogue])
  const byId = useMemo(() => new Map(catalogue.map((i) => [i.id, i])), [catalogue])
  return <SuggestInput value={value} onChange={onChange} suggestions={list} placeholder={placeholder} onPick={(s) => { const i = byId.get(s.value); if (i) onPick?.(i) }} />
}

/** Retrouve le produit du catalogue correspondant à ce qui a été tapé (nom exact, puis nom approchant). */
export function resolveProduct(text: string, catalogue: Ingredient[], match: (t: string, c: Ingredient[]) => Ingredient | null): Ingredient | undefined {
  const t = normalize(text).trim()
  if (!t) return undefined
  const strip = (s: string) => normalize(s.replace(/\(.*?\)/g, '')).trim()
  return catalogue.find((i) => normalize(i.name) === t || strip(i.name) === t || (i.plural_name && normalize(i.plural_name) === t))
    ?? match(text, catalogue) ?? undefined
}
