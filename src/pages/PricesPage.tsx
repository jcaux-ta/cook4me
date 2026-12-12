import { useMemo, useState } from 'react'
import { useData } from '../data/DataContext'
import { normalize } from '../lib/parser'
import { slugify } from '../lib/store'
import { formatEuro } from '../lib/quantities'
import type { BaseUnit, Ingredient } from '../lib/types'

const UNIT_PRICE: Record<BaseUnit, string> = { g: '€/kg', ml: '€/L', piece: '€/pièce' }
const AISLES = ['Fruits et légumes', 'Boucherie et volaille', 'Poissonnerie', 'Crèmerie et fromages', 'Épicerie salée', 'Conserves et bocaux', 'Surgelés', 'Épices et condiments', 'Boissons', 'Divers']

const blank = (): Ingredient => ({
  id: '', name: '', aisle: 'Divers', unit: 'g', price: null, pack_size: null, pack_label: null, is_staple: false,
  is_seasoning: false, plural_name: null, piece_singular: null, piece_plural: null, grams_per_cc: null,
})

export function PricesPage() {
  const { ingredients, saveIngredient, settings } = useData()
  const [q, setQ] = useState('')
  const [editing, setEditing] = useState<Ingredient | null>(null)
  const [error, setError] = useState<string | null>(null)

  const groups = useMemo(() => {
    const nq = normalize(q)
    const g = new Map<string, Ingredient[]>()
    for (const i of ingredients) {
      if (nq && !normalize(i.name).includes(nq)) continue
      g.set(i.aisle, [...(g.get(i.aisle) ?? []), i])
    }
    return [...g.entries()].sort(([a], [b]) => AISLES.indexOf(a) - AISLES.indexOf(b))
  }, [ingredients, q])

  const save = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!editing) return
    const ing = { ...editing, id: editing.id || slugify(editing.name) }
    if (!ing.id) return
    try { await saveIngredient(ing); setEditing(null); setError(null) } catch (x) { setError(String((x as Error).message ?? x)) }
  }

  return (
    <div className="page">
      <header className="page-head">
        <h1>Prix des ingrédients</h1>
        <button className="btn small" onClick={() => setEditing(blank())}>+ Ajouter</button>
      </header>
      <p className="muted small">Prix moyens estimés en supermarché. Ils servent au coût des fiches et, plus tard, au budget de la semaine (paquets entiers). Coefficient de ton magasin : ×{settings.price_coefficient.toLocaleString('fr-FR')}.</p>
      <input className="search" type="search" placeholder="Chercher un ingrédient…" value={q} onChange={(e) => setQ(e.target.value)} />

      {editing && (
        <form className="form card-form" onSubmit={save}>
          <h2>{editing.id ? editing.name : 'Nouvel ingrédient'}</h2>
          <label>Nom<input required value={editing.name} onChange={(e) => setEditing({ ...editing, name: e.target.value })} /></label>
          <div className="grid2">
            <label>Rayon
              <select value={editing.aisle} onChange={(e) => setEditing({ ...editing, aisle: e.target.value })}>
                {AISLES.map((a) => <option key={a}>{a}</option>)}
              </select>
            </label>
            <label>Se compte en
              <select value={editing.unit} disabled={!!editing.id} onChange={(e) => setEditing({ ...editing, unit: e.target.value as BaseUnit })}>
                <option value="g">grammes</option><option value="ml">millilitres</option><option value="piece">pièces</option>
              </select>
            </label>
            <label>Prix ({UNIT_PRICE[editing.unit]})
              <input inputMode="decimal" value={editing.price ?? ''} onChange={(e) => setEditing({ ...editing, price: e.target.value === '' ? null : Number(e.target.value.replace(',', '.')) })} />
            </label>
            <label>Paquet ({editing.unit === 'piece' ? 'pièces' : editing.unit})
              <input inputMode="decimal" value={editing.pack_size ?? ''} placeholder="vrac" onChange={(e) => setEditing({ ...editing, pack_size: e.target.value === '' ? null : Number(e.target.value.replace(',', '.')) })} />
            </label>
          </div>
          <label>Format d’achat<input value={editing.pack_label ?? ''} placeholder="paquet de 500 g" onChange={(e) => setEditing({ ...editing, pack_label: e.target.value || null })} /></label>
          <div className="checks">
            <label><input type="checkbox" checked={editing.is_staple} onChange={(e) => setEditing({ ...editing, is_staple: e.target.checked })} /> Produit de base (huile, épices…)</label>
            <label><input type="checkbox" checked={editing.is_seasoning} onChange={(e) => setEditing({ ...editing, is_seasoning: e.target.checked })} /> Assaisonnement</label>
          </div>
          {error && <p className="error">{error}</p>}
          <div className="actions">
            <button type="button" className="btn ghost" onClick={() => setEditing(null)}>Annuler</button>
            <button className="btn">Enregistrer</button>
          </div>
        </form>
      )}

      {groups.map(([aisle, list]) => (
        <section key={aisle}>
          <h2 className="aisle">{aisle}</h2>
          <ul className="price-list">
            {list.map((i) => (
              <li key={i.id} onClick={() => setEditing(i)}>
                <span>{i.name}{i.is_staple && <small className="muted"> · base</small>}<br /><small className="muted">{i.pack_label ?? 'vrac'}</small></span>
                <span className="price">{i.price === null ? <em className="warn">à renseigner</em> : `${formatEuro(i.price)} ${UNIT_PRICE[i.unit].slice(2)}`}</span>
              </li>
            ))}
          </ul>
        </section>
      ))}
    </div>
  )
}
