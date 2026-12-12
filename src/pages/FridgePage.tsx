import { useMemo, useState } from 'react'
import { useData } from '../data/DataContext'
import { formatQuantity } from '../lib/quantities'
import { matchIngredient } from '../lib/parser'
import { ProductInput, resolveProduct, suggestProducts } from '../components/ProductInput'
import type { PantryItem } from '../lib/menu'
import type { BaseUnit } from '../lib/types'

const LOCATIONS: { id: PantryItem['location']; label: string; icon: string }[] = [
  { id: 'frigo', label: 'Frigo', icon: '🧊' },
  { id: 'placard', label: 'Placard', icon: '🥫' },
  { id: 'congelateur', label: 'Congélateur', icon: '❄️' },
]
const UNIT_LABEL: Record<BaseUnit, string> = { g: 'g', ml: 'ml', piece: 'pièce(s)' }

export function FridgePage() {
  const { pantry, ingredients, ingredientMap, recipes, savePantryItem, deletePantryItem } = useData()
  const [text, setText] = useState('')
  const [qty, setQty] = useState('')
  const [loc, setLoc] = useState<PantryItem['location']>('frigo')
  const [error, setError] = useState<string | null>(null)
  const ing = useMemo(() => resolveProduct(text, ingredients, matchIngredient), [text, ingredients])

  const usage = useMemo(() => {
    const m = new Map<string, number>()
    for (const r of recipes) if (!r.hidden && r.kind === 'recette') for (const ri of r.ingredients) if (ri.ingredient_id) m.set(ri.ingredient_id, (m.get(ri.ingredient_id) ?? 0) + 1)
    return m
  }, [recipes])

  const add = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!text.trim()) return
    setError(null)
    const q = qty.trim() === '' ? null : Number(qty.replace(',', '.'))
    try {
      const existing = ing && pantry.find((p) => p.ingredient_id === ing.id && p.location === loc)
      if (existing) {
        await savePantryItem({ ...existing, quantity: q === null ? existing.quantity : (existing.quantity ?? 0) + q })
      } else {
        await savePantryItem({ ingredient_id: ing?.id ?? null, name: ing ? null : text.trim(), quantity: q, unit: ing?.unit ?? null, location: loc, origin: 'manuel', expires_on: null })
      }
      setText(''); setQty('')
    } catch (x) { setError((x as Error).message) }
  }

  const setQuantity = (p: PantryItem, v: string) => {
    const q = v.trim() === '' ? null : Number(v.replace(',', '.'))
    if (q !== null && Number.isNaN(q)) return
    savePantryItem({ ...p, quantity: q }).catch((x) => setError((x as Error).message))
  }

  return (
    <div className="page">
      <header className="page-head"><h1>Frigo</h1><span className="muted">{pantry.length} produit{pantry.length > 1 ? 's' : ''}</span></header>
      <p className="muted small">Ce que vous avez déjà. Le menu privilégie les recettes qui l’utilisent, et ces quantités comptent 0 € dans le budget.</p>

      <form className="form card-form" onSubmit={add}>
        <label>Produit<ProductInput value={text} onChange={setText} catalogue={ingredients} placeholder="Carottes, lait de coco…" /></label>
        <div className="grid2">
          <label>Quantité {ing ? `(${UNIT_LABEL[ing.unit]})` : ''}<input inputMode="decimal" value={qty} onChange={(e) => setQty(e.target.value)} placeholder={ing?.unit === 'piece' ? '2' : '500'} /></label>
          <label>Où
            <select value={loc} onChange={(e) => setLoc(e.target.value as PantryItem['location'])}>
              {LOCATIONS.map((l) => <option key={l.id} value={l.id}>{l.icon} {l.label}</option>)}
            </select>
          </label>
        </div>
        {text && !ing && suggestProducts(text, ingredients).length === 0 && <p className="warn small">Hors catalogue : il sera noté, mais le menu ne pourra pas s’en servir.</p>}
        {ing && <p className="muted small">{ing.name !== text.trim() && <>Reconnu : <strong>{ing.name}</strong>. </>}Utilisé dans {usage.get(ing.id) ?? 0} recette(s).</p>}
        {error && <p className="error">{error}</p>}
        <button className="btn" disabled={!text.trim()}>Ajouter</button>
      </form>

      {LOCATIONS.map((l) => {
        const items = pantry.filter((p) => p.location === l.id)
        if (!items.length) return null
        return (
          <section key={l.id}>
            <h2 className="aisle">{l.icon} {l.label}</h2>
            <ul className="price-list">
              {items.map((p) => {
                const i = p.ingredient_id ? ingredientMap.get(p.ingredient_id) : undefined
                return (
                  <li key={p.id} className="pantry-row">
                    <span>
                      {i?.name ?? p.name}
                      {p.origin === 'reste_paquet' && <small className="muted"> · reste de paquet</small>}
                      <br /><small className="muted">{p.quantity === null ? 'quantité non précisée' : formatQuantity(p.quantity, (i?.unit ?? 'piece') as BaseUnit, i)}</small>
                    </span>
                    <span className="pantry-actions">
                      <input inputMode="decimal" defaultValue={p.quantity ?? ''} aria-label="Quantité" onBlur={(e) => setQuantity(p, e.target.value)} />
                      <button className="link danger" aria-label="Retirer" onClick={() => deletePantryItem(p.id)}>✕</button>
                    </span>
                  </li>
                )
              })}
            </ul>
          </section>
        )
      })}
      {pantry.length === 0 && <div className="empty"><p className="big-emoji">🧊</p><p>Le frigo est vide. Ajoute ce que vous avez avant de générer le menu.</p></div>}
    </div>
  )
}
