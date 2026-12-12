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
      else if (q.length >= 3 && n.includes(q)) score = Math.max(score, 1)
    }
    if (score) scored.push({ ing, score })
  }
  return scored.sort((a, b) => b.score - a.score || a.ing.name.localeCompare(b.ing.name, 'fr')).slice(0, max).map((s) => s.ing)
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
  const [open, setOpen] = useState(false)
  const list = useMemo(() => suggestProducts(value, catalogue), [value, catalogue])
  const exact = list.length === 1 && normalize(list[0].name) === normalize(value)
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
      {open && list.length > 0 && !exact && (
        <ul className="suggestions" role="listbox">
          {list.map((ing) => (
            <li key={ing.id} role="option" aria-selected={false}
              onMouseDown={(e) => e.preventDefault()}
              onClick={() => { onChange(ing.name); onPick?.(ing); setOpen(false) }}>
              {ing.name}<small className="muted"> · {ing.aisle}</small>
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}

/** Retrouve le produit du catalogue correspondant à ce qui a été tapé (nom exact, puis nom approchant). */
export function resolveProduct(text: string, catalogue: Ingredient[], match: (t: string, c: Ingredient[]) => Ingredient | null): Ingredient | undefined {
  const t = normalize(text).trim()
  if (!t) return undefined
  const strip = (s: string) => normalize(s.replace(/\(.*?\)/g, '')).trim()
  return catalogue.find((i) => normalize(i.name) === t || strip(i.name) === t || (i.plural_name && normalize(i.plural_name) === t))
    ?? match(text, catalogue) ?? undefined
}
