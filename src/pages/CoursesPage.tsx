import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { usePortionScale } from '../data/usePlan'
import * as store from '../lib/store'
import { useLiveRefresh } from '../lib/live'
import { addDays, defaultWeek, menuBudget, parseISODate, type Menu } from '../lib/menu'
import {
  OTHER_AISLE, STAPLES_AISLE, aisleRank, applyPantryUpdate, buildShoppingList, listIsStale, mergeShoppingList,
  newCoefficient, pantryUpdate, rawEstimate, type ShoppingItem,
} from '../lib/shopping'
import { formatEuro, formatPacks, formatQuantity } from '../lib/quantities'
import type { BaseUnit, Ingredient } from '../lib/types'
import { matchIngredient } from '../lib/parser'
import { ProductInput, resolveProduct } from '../components/ProductInput'

const fmtDate = (iso: string) => parseISODate(iso).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long' })

function itemName(i: ShoppingItem, ing: Ingredient | undefined): string {
  if (!ing) return i.name ?? '?'
  if (ing.unit === 'piece' && ing.plural_name && (i.quantity ?? 0) > 1) return ing.plural_name
  return ing.name
}

function itemDetail(i: ShoppingItem, ing: Ingredient | undefined): string | null {
  if (!ing || i.quantity === null) return null
  // Vendu à la pièce (botte, citron…) : on affiche ce qu'on achète, pas une demi-botte
  const need = formatQuantity(ing.pack_size === 1 && i.packs ? i.packs : i.quantity, ing.unit as BaseUnit, ing)
  if (i.aisle === STAPLES_AISLE) return `pour la semaine : ${need}`
  // Boîte de conserve : on précise laquelle (« 3 boîtes de 400 g (250 g égouttés) »)
  const packs = ing.pack_size === 1 && i.packs ? formatPacks(i.packs, ing) : null
  if (packs) return packs
  if (i.packs && ing.pack_label && (ing.pack_size ?? 0) > 1) return `${i.packs} × ${ing.pack_label} · besoin ${need}`
  if (ing.unit === 'piece' && ing.piece_weight && !i.packs) return `${need} · environ ${formatQuantity(Math.round(i.quantity * ing.piece_weight / 10) * 10, 'g')}`
  if (ing.unit === 'piece' && !ing.piece_singular) return `quantité : ${need}`
  return need
}

export function CoursesPage() {
  const { recipeById, ingredients, ingredientMap, settings, pantry, savePantryItem, deletePantryItem, saveSetting } = useData()
  const [params] = useSearchParams()
  const [week, setWeek] = useState(() => params.get('semaine') ?? defaultWeek())
  const [menu, setMenu] = useState<Menu | null>(null)
  const [items, setItems] = useState<ShoppingItem[]>([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [hideChecked, setHideChecked] = useState(false)
  const [extra, setExtra] = useState('')
  const [receipt, setReceipt] = useState('')
  const [done, setDone] = useState<string | null>(null)
  const [busy, setBusy] = useState(false)

  const byId = recipeById
  const scale = usePortionScale()
  const fresh = useMemo(() => (menu ? buildShoppingList(menu, byId, ingredientMap, pantry, settings.price_coefficient, scale) : []), [menu, byId, ingredientMap, pantry, settings.price_coefficient, scale])
  const finished = menu?.status === 'termine'
  const stale = !!menu && !finished && items.length > 0 && listIsStale(items, fresh)

  const load = useCallback(async (quiet = false) => {
    if (!quiet) setLoading(true)
    try {
      const m = await store.loadMenu(week)
      setMenu(m)
      setItems(m?.id ? await store.loadShopping(m.id) : [])
      setError(null)
    } catch (e) { setError((e as Error).message) } finally { if (!quiet) setLoading(false) }
  }, [week])

  useEffect(() => { setDone(null); load() }, [load])

  // L'autre téléphone change le menu ou coche aussi : on relit menu et liste dès qu'il prévient,
  // au retour sur l'app, et toutes les 15 s tant que l'écran est ouvert.
  const busyRef = useRef(false)
  busyRef.current = busy || loading
  const shownWeek = useRef(week)
  shownWeek.current = week
  const refreshRemote = useCallback(async () => {
    if (busyRef.current) return
    try {
      const m = await store.loadMenu(week)
      if (m && m.days.length === 0) return // relu pendant un enregistrement sur l'autre téléphone
      const list = m?.id ? await store.loadShopping(m.id) : []
      if (busyRef.current || shownWeek.current !== week) return
      setMenu((cur) => (JSON.stringify(cur) === JSON.stringify(m) ? cur : m))
      // Liste vide d'un coup : souvent l'autre téléphone en train de la réécrire, on attend la suite.
      setItems((cur) => (JSON.stringify(cur) === JSON.stringify(list) || (list.length === 0 && cur.length > 0) ? cur : list))
    } catch { /* réseau : on réessaiera */ }
  }, [week])
  useLiveRefresh(['menu', 'shopping'], refreshRemote, 15000)

  // Première ouverture : la liste est créée à partir du menu.
  useEffect(() => {
    if (loading || !menu?.id || finished || items.length > 0 || fresh.length === 0) return
    store.replaceShopping(menu.id, fresh).then(setItems).catch((e) => setError((e as Error).message))
  }, [loading, menu, finished, items.length, fresh])

  const refresh = async () => {
    if (!menu?.id) return
    try { setItems(await store.replaceShopping(menu.id, mergeShoppingList(items, fresh))) } catch (e) { setError((e as Error).message) }
  }

  const toggle = (i: ShoppingItem) => {
    if (!menu?.id || !i.id) return
    setItems((list) => list.map((x) => (x.id === i.id ? { ...x, checked: !x.checked } : x)))
    store.updateShoppingItem(menu.id, i.id, { checked: !i.checked }).catch((e) => setError((e as Error).message))
  }

  const addExtra = async (e: React.FormEvent) => {
    e.preventDefault()
    const name = extra.trim()
    if (!name || !menu?.id) return
    const ing = resolveProduct(name, ingredients, matchIngredient)
    try {
      const saved = await store.addShoppingItem(menu.id, {
        ingredient_id: ing?.id ?? null, name: ing ? null : name, quantity: null, unit: null, packs: null,
        aisle: ing?.aisle ?? OTHER_AISLE, estimated_cost: null, off_menu: true, checked: false,
      })
      setItems((l) => [...l, saved])
      setExtra('')
    } catch (x) { setError((x as Error).message) }
  }

  const removeExtra = (i: ShoppingItem) => {
    if (!menu?.id || !i.id) return
    setItems((l) => l.filter((x) => x.id !== i.id))
    store.deleteShoppingItem(menu.id, i.id).catch((e) => setError((e as Error).message))
  }

  const preview = useMemo(() => (menu ? pantryUpdate(menu, items, byId, ingredientMap, pantry, scale) : null), [menu, items, byId, ingredientMap, pantry, scale])

  const finish = async () => {
    if (!menu || !preview) return
    const actual = receipt.trim() === '' ? null : Number(receipt.replace(',', '.').replace(/[^\d.]/g, ''))
    if (actual !== null && (Number.isNaN(actual) || actual <= 0)) { setError('Montant du ticket invalide.'); return }
    setBusy(true)
    try {
      const estimated = Math.round(rawEstimate(items, settings.price_coefficient) * 100) / 100
      const { save, remove } = applyPantryUpdate(pantry, preview)
      for (const p of save) await savePantryItem(p)
      for (const id of remove) await deletePantryItem(id)
      await store.finishShopping(menu, actual !== null ? { estimated, actual } : null)
      let msg = `Courses faites. ${preview.leftovers.length} ${preview.leftovers.length > 1 ? 'restes de paquets rangés' : 'reste de paquet rangé'} dans le frigo.`
      if (actual !== null) {
        const coef = newCoefficient(await store.loadReceipts())
        if (coef !== settings.price_coefficient) await saveSetting('price_coefficient', coef)
        msg += ` Ticket ${formatEuro(actual)} pour ${formatEuro(estimated * settings.price_coefficient)} estimés : les prix sont maintenant comptés ×${coef.toFixed(2).replace(".", ",")}.`
      }
      setDone(msg)
      setMenu({ ...menu, status: 'termine', receipt_amount: actual })
      setReceipt('')
    } catch (e) { setError((e as Error).message) } finally { setBusy(false) }
  }

  const share = async () => {
    const lines: string[] = []
    let aisle = ''
    for (const i of items.filter((x) => !x.checked && x.aisle !== STAPLES_AISLE)) {
      const a = i.off_menu ? 'Hors menu' : i.aisle
      if (a !== aisle) { lines.push(`\n${a}`); aisle = a }
      const ing = i.ingredient_id ? ingredientMap.get(i.ingredient_id) : undefined
      const d = itemDetail(i, ing)
      lines.push(`- ${itemName(i, ing)}${d ? ` (${d})` : ''}`)
    }
    const text = `Courses semaine du ${fmtDate(week)}\n${lines.join('\n')}`
    try {
      if (navigator.share) await navigator.share({ text })
      else { await navigator.clipboard.writeText(text); setDone('Liste copiée.') }
    } catch { /* partage annulé */ }
  }

  const menuItems = items.filter((i) => !i.off_menu)
  const groups = useMemo(() => {
    const m = new Map<string, ShoppingItem[]>()
    for (const i of menuItems) { if (!m.has(i.aisle)) m.set(i.aisle, []); m.get(i.aisle)!.push(i) }
    return [...m.entries()].sort((a, b) => aisleRank(a[0]) - aisleRank(b[0]) || a[0].localeCompare(b[0], 'fr'))
  }, [menuItems])
  const offMenu = items.filter((i) => i.off_menu)
  const toBuy = items.filter((i) => i.aisle !== STAPLES_AISLE)
  const checkedCount = toBuy.filter((i) => i.checked).length
  const budget = menu ? menuBudget(menu, byId, ingredientMap, pantry, settings.price_coefficient, scale) : null
  const listCost = menuItems.reduce((s, i) => s + (i.estimated_cost ?? 0), 0)

  const row = (i: ShoppingItem, removable = false) => {
    const ing = i.ingredient_id ? ingredientMap.get(i.ingredient_id) : undefined
    if (hideChecked && i.checked) return null
    const detail = itemDetail(i, ing)
    return (
      <li key={i.id ?? i.ingredient_id ?? i.name} className={`shop-row ${i.checked ? 'done' : ''}`}>
        <label>
          <input type="checkbox" checked={i.checked} onChange={() => toggle(i)} />
          <span>{itemName(i, ing)}{detail && <><br /><small className="muted">{detail}</small></>}</span>
        </label>
        {removable
          ? <button className="link danger" aria-label="Retirer" onClick={() => removeExtra(i)}>✕</button>
          : i.estimated_cost ? <span className="price">{formatEuro(i.estimated_cost)}</span> : null}
      </li>
    )
  }

  return (
    <div className="page courses-page">
      <header className="page-head">
        <h1>Courses</h1>
        <div className="week-nav">
          <button className="round small" aria-label="Semaine précédente" onClick={() => setWeek(addDays(week, -7))}>‹</button>
          <span>Semaine du {fmtDate(week)}</span>
          <button className="round small" aria-label="Semaine suivante" onClick={() => setWeek(addDays(week, 7))}>›</button>
        </div>
      </header>
      {error && <p className="error">{error}</p>}
      {done && <p className="ok-box">{done}</p>}

      {loading ? <p className="muted">Chargement…</p> : !menu ? (
        <div className="empty">
          <p className="big-emoji">🛒</p>
          <p>Pas de menu pour cette semaine, donc pas de liste.</p>
          <Link className="btn" to="/">Faire le menu</Link>
        </div>
      ) : (
        <>
          <div className="budget">
            <div className="budget-top">
              <span>{checkedCount} / {toBuy.length} dans le caddie</span>
              <strong>{formatEuro(listCost)}</strong>
            </div>
            <div className="bar"><span style={{ width: `${toBuy.length ? (checkedCount / toBuy.length) * 100 : 0}%` }} /></div>
            <small className="muted">
              Estimation au paquet entier, frigo déduit
              {budget && budget.guestsExtra > 0.5 && <>, dont {formatEuro(budget.guestsExtra)} pour les invités (hors budget)</>}
              . Le hors menu n’est pas compté.
            </small>
          </div>

          {menu.status === 'brouillon' && <p className="warn small">Le menu n’est pas encore validé : la liste suivra ses changements.</p>}
          {stale && (
            <div className="stale">
              <span>Le menu a changé depuis la liste.</span>
              <button className="btn small" onClick={refresh}>Mettre à jour</button>
            </div>
          )}

          <div className="list-tools">
            <label className="small"><input type="checkbox" checked={hideChecked} onChange={(e) => setHideChecked(e.target.checked)} /> Cacher ce qui est coché</label>
            <button className="link" onClick={share}>📤 Partager</button>
          </div>

          {groups.filter(([a]) => a !== STAPLES_AISLE).map(([aisle, list]) => (
            <section key={aisle}>
              <h2 className="aisle">{aisle}</h2>
              <ul className="shop-list">{list.map((i) => row(i))}</ul>
            </section>
          ))}

          <section>
            <h2 className="aisle">Hors menu <small>(hors budget)</small></h2>
            {offMenu.length > 0 && <ul className="shop-list">{offMenu.map((i) => row(i, true))}</ul>}
            <form className="inline-add" onSubmit={addExtra}>
              <ProductInput value={extra} onChange={setExtra} catalogue={ingredients} placeholder="Café, yaourts, papier toilette…" />
              <button className="btn small" disabled={!extra.trim()}>Ajouter</button>
            </form>
          </section>

          {groups.some(([a]) => a === STAPLES_AISLE) && (
            <details className="staples">
              <summary>{STAPLES_AISLE} ({groups.find(([a]) => a === STAPLES_AISLE)![1].length})</summary>
              <p className="muted small">Huile, sel, épices… comptés à part dans le budget. Vérifie qu’il vous en reste et coche au fur et à mesure.</p>
              <ul className="shop-list">{groups.find(([a]) => a === STAPLES_AISLE)![1].map((i) => row(i))}</ul>
            </details>
          )}

          {finished ? (
            <div className="finish card-form">
              <p><strong>✓ Courses faites</strong>{menu.receipt_amount != null && <> · ticket {formatEuro(menu.receipt_amount)}</>}</p>
              <p className="muted small">Les restes de paquets sont dans le frigo. Prix comptés ×{settings.price_coefficient.toFixed(2).replace(".", ",")} d’après vos tickets.</p>
            </div>
          ) : (
            <div className="finish card-form">
              <h2>Courses terminées ?</h2>
              <label>Montant du ticket, sans le hors menu (facultatif)
                <input inputMode="decimal" value={receipt} onChange={(e) => setReceipt(e.target.value)} placeholder="98,40" />
              </label>
              <p className="muted small">
                Le ticket règle les prix des prochaines estimations.
                {preview && preview.leftovers.length > 0 && <> {preview.leftovers.length > 1 ? `${preview.leftovers.length} restes de paquets iront` : '1 reste de paquet ira'} dans le frigo ({preview.leftovers.slice(0, 3).map((l) => ingredientMap.get(l.ingredient_id)?.name.toLowerCase()).join(', ')}{preview.leftovers.length > 3 ? '…' : ''}).</>}
                {preview && preview.consume.length > 0 && <> Ce que le menu prend dans le frigo en sera retiré.</>}
              </p>
              <button className="btn" disabled={busy} onClick={finish}>{busy ? 'Un instant…' : '✓ Courses faites'}</button>
            </div>
          )}
        </>
      )}
    </div>
  )
}
