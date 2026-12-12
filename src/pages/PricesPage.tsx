import { useEffect, useMemo, useRef, useState } from 'react'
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
  const formRef = useRef<HTMLFormElement>(null)
  // Texte tapé (on garde « 1, » le temps d'écrire « 1,5 »)
  const [priceText, setPriceText] = useState('')
  const [packText, setPackText] = useState('')
  const [weightText, setWeightText] = useState('')
  const [mode, setModeState] = useState<'paquet' | 'unite' | 'poids'>('paquet')
  const byWeight = mode === 'poids' && editing?.unit === 'piece'
  const fmt = (n: number | null) => (n === null ? '' : String(n).replace('.', ','))
  const open = (i: Ingredient) => {
    const m = i.pack_size ? 'paquet' : i.unit === 'piece' && !i.piece_weight ? 'unite' : 'poids'
    setEditing(i); setModeState(m); setError(null)
    setPackText(fmt(i.pack_size)); setWeightText(fmt(i.piece_weight ?? null))
    // Au poids, une pièce s'affiche en €/kg
    setPriceText(m === 'poids' && i.unit === 'piece' && i.price !== null && i.piece_weight ? fmt(Math.round((i.price / i.piece_weight) * 100000) / 100) : fmt(i.price))
  }
  const setMode = (m: 'paquet' | 'unite' | 'poids') => {
    if (!editing) return
    if (m === 'paquet' && !packText) setPackText(editing.unit === 'piece' ? '6' : '500')
    // On passe d'un prix à la pièce à un prix au kilo (ou l'inverse)
    const w = parse(weightText)
    const p = parse(priceText)
    if (editing.unit === 'piece' && w && p !== null) {
      if (m === 'poids' && mode !== 'poids') setPriceText(fmt(Math.round((p / w) * 100000) / 100))
      if (m !== 'poids' && mode === 'poids') setPriceText(fmt(Math.round(p * w / 10) / 100))
    }
    setModeState(m)
  }
  const parse = (t: string) => { const n = Number(t.trim().replace(',', '.')); return t.trim() === '' || !Number.isFinite(n) || n < 0 ? null : n }
  // Le formulaire s'ouvre en haut de la page : on y remonte quand on touche un ingrédient.
  useEffect(() => { if (editing) formRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' }) }, [editing?.id])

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
    const price = parse(priceText)
    const weight = parse(weightText)
    if (byWeight && !weight) { setError('Indique le poids moyen d’une pièce.'); return }
    const label = mode === 'paquet' ? editing.pack_label : mode === 'unite' ? 'à l’unité' : 'au poids (vrac)'
    const ing: Ingredient = {
      ...editing, id: editing.id || slugify(editing.name), pack_label: label,
      pack_size: mode === 'paquet' ? parse(packText) || editing.pack_size || 1 : null,
      // Pièce au poids : on garde un prix par pièce (calculé), et son poids moyen
      price: byWeight && price !== null ? Math.round(price * weight! / 10) / 100 : price,
      piece_weight: byWeight ? weight : editing.piece_weight ? null : editing.piece_weight,
    }
    if (!ing.id) return
    try { await saveIngredient(ing); setEditing(null); setError(null) } catch (x) { setError(String((x as Error).message ?? x)) }
  }

  return (
    <div className="page">
      <header className="page-head">
        <h1>Prix des ingrédients</h1>
        <button className="btn small" onClick={() => open(blank())}>+ Ajouter</button>
      </header>
      <p className="muted small">Prix moyens estimés en supermarché. Ils servent au coût des fiches et, au budget de la semaine (paquets entiers, sauf ce qui s’achète au poids). Coefficient de ton magasin : ×{settings.price_coefficient.toLocaleString('fr-FR')}.</p>
      <input className="search" type="search" placeholder="Chercher un ingrédient…" value={q} onChange={(e) => setQ(e.target.value)} />

      {editing && (
        <form ref={formRef} className="form card-form" onSubmit={save}>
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
            <label>{byWeight ? 'Prix (€/kg)' : `Prix (${UNIT_PRICE[editing.unit]})`}
              <input inputMode="decimal" value={priceText} onChange={(e) => setPriceText(e.target.value)} />
            </label>
          </div>
          <div className="buy-mode">
            <span className="small muted">Format d’achat</span>
            <div className="segmented">
              <button type="button" className={mode === 'paquet' ? 'on' : ''} onClick={() => setMode('paquet')}>Au paquet</button>
              {editing.unit === 'piece' && <button type="button" className={mode === 'unite' ? 'on' : ''} onClick={() => setMode('unite')}>À l’unité</button>}
              <button type="button" className={mode === 'poids' ? 'on' : ''} onClick={() => setMode('poids')}>Au poids (vrac)</button>
            </div>
          </div>
          {mode === 'paquet' && (
            <div className="grid2">
              <label>Contenu du paquet ({editing.unit === 'piece' ? 'pièces' : editing.unit})
                <input inputMode="decimal" value={packText} onChange={(e) => setPackText(e.target.value)} />
              </label>
              <label>Nom du format<input value={editing.pack_label ?? ''} placeholder="sachet de 1 kg" onChange={(e) => setEditing({ ...editing, pack_label: e.target.value || null })} /></label>
            </div>
          )}
          {mode === 'unite' && <p className="muted small">On achète juste le nombre de pièces nécessaires.</p>}
          {mode === 'poids' && editing.unit === 'piece' && (
            <label>Poids moyen d’{editing.piece_singular ? `une ${editing.piece_singular}` : 'une pièce'} (g)
              <input inputMode="decimal" value={weightText} placeholder="150" onChange={(e) => setWeightText(e.target.value)} />
            </label>
          )}
          {mode === 'poids' && <p className="muted small">On achète juste la quantité nécessaire : le coût suit le poids, sans arrondir au paquet.</p>}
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
              <li key={i.id} onClick={() => open(i)}>
                <span>{i.name}{i.is_staple && <small className="muted"> · base</small>}<br /><small className="muted">{i.pack_size ? i.pack_label ?? `paquet de ${i.pack_size}` : i.unit === 'piece' && !i.piece_weight ? 'à l’unité' : `au poids (vrac)${i.piece_weight ? ` · ≈ ${fmt(i.piece_weight)} g pièce` : ''}`}</small></span>
                <span className="price">{i.price === null ? <em className="warn">à renseigner</em> : i.unit === 'piece' && i.piece_weight && !i.pack_size ? `${formatEuro(i.price / i.piece_weight * 1000)}/kg` : `${formatEuro(i.price)}${UNIT_PRICE[i.unit].slice(1)}`}</span>
              </li>
            ))}
          </ul>
        </section>
      ))}
    </div>
  )
}
