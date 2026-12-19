import { useCallback, useEffect, useMemo, useRef, useState } from 'react'
import { Link, useSearchParams } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { usePlanOptions, usePortionScale } from '../data/usePlan'
import * as store from '../lib/store'
import { useLiveRefresh } from '../lib/live'
import {
  DAY_NAMES, addDays, baseServings, dayPortions, defaultWeek, emptyWeek, menuBudget, nextCake, planMenu, refreshParts,
  parseISODate, servingsForGuests, type Menu, type MenuDay, type MenuHistory,
} from '../lib/menu'
import { isEligible } from '../lib/planner'
import { analyzeMenu, type DayInfo } from '../lib/planner/report'
import { recipeNutrition } from '../lib/nutrition'
import { WeekBalance } from '../components/WeekBalance'
import { currentSeason, formatEuro, formatMinutes, formatQuantity, recipeCost } from '../lib/quantities'
import { CATEGORY_ICON, CATEGORY_LABEL, canMake, familyLabel } from '../lib/meta'
import { isRecipeAllowed } from '../lib/avoid'
import { normalize } from '../lib/parser'
import { Illustration } from '../components/Illustration'
import type { Category, Ingredient, Recipe } from '../lib/types'


const fmtDate = (iso: string) => parseISODate(iso).toLocaleDateString('fr-FR', { day: 'numeric', month: 'long' })

export function MenuPage() {
  const { recipes, recipeById, ingredientMap, settings, pantry, togglePin } = useData()
  // La semaine affichée est gardée dans l'adresse (#/?semaine=…) : en revenant d'une fiche,
  // on retrouve la semaine qu'on regardait, pas celle par défaut (la suivante dès le samedi).
  const [params, setParams] = useSearchParams()
  const week = /^\d{4}-\d{2}-\d{2}$/.test(params.get('semaine') ?? '') ? params.get('semaine')! : defaultWeek()
  const setWeek = (w: string) => setParams(w === defaultWeek() ? {} : { semaine: w }, { replace: true })
  const [menu, setMenu] = useState<Menu | null>(null)
  const [history, setHistory] = useState<MenuHistory>({ recentRecipeIds: new Set(), pastCakeIds: [] })
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [picking, setPicking] = useState<number | null>(null)
  const [guestEdit, setGuestEdit] = useState<number | null>(null)
  const [regenHelp, setRegenHelp] = useState(false)
  const [notes, setNotes] = useState<string[]>([])

  const byId = recipeById
  const cakes = recipes.filter((r) => r.kind === 'gateau' && !r.hidden && canMake(r, settings.equipment) && isRecipeAllowed(r, settings.avoided_foods, ingredientMap))
  const opts = usePlanOptions()
  const scale = usePortionScale()
  const household = scale.household

  useEffect(() => {
    let cancel = false
    setLoading(true)
    Promise.all([store.loadMenu(week), store.loadHistory(week)])
      .then(([m, h]) => { if (!cancel) { setMenu(m); setHistory(h); setError(null) } })
      .catch((e) => !cancel && setError(e.message))
      .finally(() => !cancel && setLoading(false))
    return () => { cancel = true }
  }, [week])

  // Le menu modifié sur l'autre téléphone s'affiche tout seul ici.
  const saving = useRef(0)
  const shownWeek = useRef(week)
  shownWeek.current = week
  const refreshMenu = useCallback(() => {
    if (saving.current > 0) return
    Promise.all([store.loadMenu(week), store.loadHistory(week)]).then(([m, h]) => {
      // Enregistrement en cours ici, semaine changée entre-temps, ou menu relu pendant
      // qu'il s'enregistre sur l'autre téléphone (jours pas encore écrits) : on attend.
      if (saving.current > 0 || shownWeek.current !== week || (m && m.days.length === 0)) return
      setMenu((cur) => (JSON.stringify(cur) === JSON.stringify(m) ? cur : m))
      setHistory(h)
    }).catch(() => {})
  }, [week])
  useLiveRefresh(['menu'], refreshMenu)

  const budget = useMemo(() => (menu ? menuBudget(menu, byId, ingredientMap, pantry, settings.price_coefficient, scale) : null), [menu, byId, ingredientMap, pantry, settings, scale])
  const report = useMemo(() => (menu ? analyzeMenu(menu, byId, ingredientMap, scale, { previous: history.previousSunday, avoided: settings.avoided_foods }) : null), [menu, byId, ingredientMap, scale, history, settings.avoided_foods])

  const persist = useCallback(async (m: Menu) => {
    setMenu(m)
    saving.current++
    try {
      const b = menuBudget(m, byId, ingredientMap, pantry, settings.price_coefficient, scale)
      const saved = await store.saveMenu(m, { estimated: Math.round(b.budget.total * 100) / 100, guests: Math.round(b.guestsExtra * 100) / 100 })
      setMenu(saved)
      setError(null)
    } catch (e) { setError((e as Error).message) } finally { saving.current-- }
  }, [byId, ingredientMap, pantry, settings, scale])

  // « Autre » : plats déjà proposés pour chaque jour (cette visite de la page), pour ne pas les reproposer
  const proposed = useRef(new Map<string, string[]>())

  const generate = (onlyDay?: number) => {
    // Les jours régénérés prennent les parts du foyer tel qu'il est réglé maintenant.
    // Un menu resté sans jours (ancien bug d'enregistrement) repart d'une semaine vide.
    const base: Menu = menu && menu.days.length > 0
      ? { ...menu, days: refreshParts(menu.days, household, onlyDay) }
      : menu
      ? { ...menu, days: emptyWeek(week, household) }
      : { week_start: week, cake_recipe_id: null, no_cake: false, cake_servings: null, status: 'brouillon', days: emptyWeek(week, household) }
    let planOpts = opts
    if (onlyDay === undefined) {
      for (let i = 0; i < 7; i++) proposed.current.delete(`${week}:${i}`)
    } else {
      const key = `${week}:${onlyDay}`
      const seen = proposed.current.get(key) ?? []
      const cur = menu?.days[onlyDay]?.recipe_id
      if (cur && !seen.includes(cur)) seen.push(cur)
      proposed.current.set(key, seen)
      planOpts = { ...opts, proposed: seen }
    }
    const { menu: next, plan } = planMenu(base, recipes, ingredientMap, pantry, history, planOpts, currentSeason(parseISODate(week)), onlyDay, scale)
    setNotes(plan.rejectedPins.map((x) => `📌 « ${x.recipe.title} » n’a pas été placée : ${x.reason}.`))
    persist(next)
  }

  // Le foyer a changé de taille (réglages) : proposer d'ajuster les parts des jours sans invités
  const fewerParts = !!menu && menu.days.some((d) => d.guests === 0 && d.servings < baseServings(d, household))
  const fitParts = () => menu && persist({ ...menu, days: menu.days.map((d) => ({ ...d, servings: servingsForGuests(d.guests, d.include_leftovers, household) })) })

  const updateDay = (i: number, patch: Partial<MenuDay>) => {
    if (!menu) return
    persist({ ...menu, days: menu.days.map((d, k) => (k === i ? { ...d, ...patch } : d)) })
  }

  const validate = async () => {
    if (!menu) return
    // Les recettes et le gâteau épinglés ont été imposés : on retire l'épingle.
    const used = [...menu.days.map((d) => d.recipe_id), menu.cake_recipe_id].filter(Boolean) as string[]
    for (const id of used) { const r = byId.get(id); if (r?.pinned) await togglePin(r) }
    await persist({ ...menu, status: 'valide' })
  }

  const pinnedCount = recipes.filter((r) => r.pinned && !r.hidden).length

  return (
    <div className="page menu-page">
      <header className="page-head">
        <h1>Menu</h1>
        <div className="week-nav">
          <button className="round small" aria-label="Semaine précédente" onClick={() => setWeek(addDays(week, -7))}>‹</button>
          <span>Semaine du {fmtDate(week)}</span>
          <button className="round small" aria-label="Semaine suivante" onClick={() => setWeek(addDays(week, 7))}>›</button>
        </div>
      </header>
      {error && <p className="error">{error}</p>}

      {loading ? <p className="muted">Chargement…</p> : !menu || menu.days.length === 0 ? (
        <div className="empty">
          <p className="big-emoji">🗓️</p>
          <p>Pas encore de menu pour cette semaine.</p>
          {pinnedCount > 0 && <p className="small">📌 {pinnedCount} recette{pinnedCount > 1 ? 's' : ''} épinglée{pinnedCount > 1 ? 's' : ''} sera placée en premier.</p>}
          {scale.needs.adjust
            ? <p className="small">🔥 Portions ajustées aux besoins de {scale.needs.people.map((p) => p.name).join(' et ')}.</p>
            : <p className="small"><Link to="/reglages">Indiquez vos besoins (kcal par jour)</Link> pour des portions ajustées à chacun.</p>}
          {pantry.length > 0 && <p className="small">🧊 Le menu privilégie ce qu’il y a dans le frigo ({pantry.length} produit{pantry.length > 1 ? 's' : ''}).</p>}
          <button className="btn" onClick={() => generate()}>Générer le menu</button>
        </div>
      ) : (
        <>
          {budget && (
            <div className={`budget ${budget.budget.total > settings.budget_cap ? 'over' : budget.budget.total > settings.budget_target ? 'warnb' : ''}`}>
              <div className="budget-top">
                <span>Courses estimées</span>
                <strong>{formatEuro(budget.budget.total)}</strong>
              </div>
              {menu.receipt_amount != null && <p className="small">🧾 Ticket de caisse : <strong>{formatEuro(menu.receipt_amount)}</strong></p>}
              <div className="bar"><span style={{ width: `${Math.min(100, (budget.budget.total / settings.budget_cap) * 100)}%` }} /><i style={{ left: `${(settings.budget_target / settings.budget_cap) * 100}%` }} /></div>
              <small className="muted">Objectif {formatEuro(settings.budget_target)} · plafond {formatEuro(settings.budget_cap)} · paquets entiers, frigo déduit · dont produits de base {formatEuro(budget.budget.staples)}</small>
              {budget.guestsByDay.map((g) => (
                <p key={g.day} className="small guests-line">+{formatEuro(g.extra)} pour les invités de {DAY_NAMES[(parseISODate(g.day).getDay() + 6) % 7].toLowerCase()} (hors budget)</p>
              ))}
            </div>
          )}

          {notes.map((n) => <p key={n} className="note small">{n}</p>)}
          {fewerParts && (
            <p className="stale">
              <span>Votre foyer compte {household} personnes : les parts de ce menu sont prévues pour moins.</span>
              <button className="btn small" onClick={fitParts}>Ajuster</button>
            </p>
          )}

          <ol className="days">
            {menu.days.map((d, i) => {
              const r = d.recipe_id ? byId.get(d.recipe_id) : undefined
              const prevDay = i > 0 ? menu.days[i - 1] : history.previousSunday
              const prev = prevDay?.include_leftovers && !prevDay.skipped ? byId.get(prevDay.recipe_id ?? '') : undefined
              const cooked = r ? dayPortions(d, r, scale) : null
              const cost = r && cooked ? recipeCost(r, ingredientMap, cooked.household + cooked.guests, settings.price_coefficient).total : 0
              const factor = r ? scale.factor(r) : 1
              return (
                <li key={d.day} className={`day${d.skipped ? ' skipped' : ''}`}>
                  <div className="day-head">
                    <strong>{DAY_NAMES[i]}</strong> <span className="muted small">{fmtDate(d.day)}</span>
                    <button className={`lock ${d.locked ? 'on' : ''}`} title={d.locked ? 'Imposé : ne change pas quand on régénère' : 'Garder ce plat'} onClick={() => updateDay(i, { locked: !d.locked })}>{d.locked ? '🔒' : '🔓'}</button>
                  </div>
                  {prev && <p className="small muted lunch">Midi : restes de {prev.title.toLowerCase()}</p>}
                  {d.skipped ? (
                    <div className="skip-box">
                      <p><b>🍽️ On mange dehors ce soir</b><br />
                        <span className="small muted">Hors liste de courses et budget{d.include_leftovers ? ', pas de restes demain midi' : ''}.</span>
                        {r && <><br /><span className="small muted">Mis de côté : <s>{r.title}</s></span></>}
                      </p>
                      <button className="btn small ghost" onClick={() => updateDay(i, { skipped: false })}>{r ? 'Remettre le plat' : 'Annuler'}</button>
                    </div>
                  ) : r ? (
                    <Link to={`/recette/${r.id}?parts=${d.servings}&portions=${Math.round((cooked!.household + cooked!.guests) * 100) / 100}`} className="day-recipe">
                      <Illustration recipe={r} size="thumb" />
                      <span>
                        <span className="small muted">Ce soir</span><br />
                        <b>{r.title}</b><br />
                        <span className="small muted">{r.category && CATEGORY_LABEL[r.category]} · {familyLabel(r.family)} · ⏱ {formatMinutes((r.prep_min ?? 0) + (r.cook_min ?? 0))} · {formatEuro(cost)}</span>
                        {r.pinned && <span className="small"> · 📌</span>}{r.disliked && <span className="small"> · 👎</span>}
                        {report && <KcalLine info={report.days[i]} names={report.configured ? report.people.map((p) => p.name) : null} />}
                      </span>
                    </Link>
                  ) : <p className="muted">Aucun plat.</p>}
                  {!d.skipped && <div className="day-actions">
                    <span className="portions">
                      <button className="round small" onClick={() => updateDay(i, { servings: Math.max(1, d.servings - 1), guests: 0 })}>−</button>
                      <b>{d.servings}</b> parts{Math.abs(factor - 1) > 0.02 && <small className="muted"> · ×{factor.toLocaleString('fr-FR', { maximumFractionDigits: 2 })}</small>}
                      <button className="round small" onClick={() => updateDay(i, { servings: d.servings + 1, guests: 0 })}>+</button>
                    </span>
                    <button className="link small" onClick={() => setGuestEdit(guestEdit === i ? null : i)}>{d.guests ? `👥 ${d.guests} invité${d.guests > 1 ? 's' : ''}` : '👥 On reçoit…'}</button>
                    <button className="link small" onClick={() => generate(i)} disabled={d.locked}>🔄 Autre</button>
                    <button className="link small" onClick={() => setPicking(i)}>Choisir</button>
                    <button className="link small" title="Restaurant, chez des amis… : le plat ne compte plus dans les courses" onClick={() => { updateDay(i, { skipped: true }); setGuestEdit(null) }}>🍽️ On mange dehors</button>
                  </div>}
                  {guestEdit === i && !d.skipped && (
                    <div className="guest-box">
                      <label className="row">On reçoit
                        <input type="number" min={0} value={d.guests} onChange={(e) => { const g = Math.max(0, Number(e.target.value) || 0); updateDay(i, { guests: g, servings: servingsForGuests(g, d.include_leftovers, household) }) }} />
                        personne(s)
                      </label>
                      <label className="row check"><input type="checkbox" checked={d.include_leftovers}
                        onChange={(e) => updateDay(i, { include_leftovers: e.target.checked, servings: servingsForGuests(d.guests, e.target.checked, household) })} /> {household} part{household > 1 ? 's' : ''} pour le déjeuner du lendemain</label>
                      <small className="muted">{d.guests} invité(s) + nous {household}{d.include_leftovers ? ` + ${household} pour demain midi` : ''} = {servingsForGuests(d.guests, d.include_leftovers, household)} parts. Le surplus est compté à part du budget.</small>
                    </div>
                  )}
                  {!d.skipped && d.servings > baseServings(d, household) && guestEdit !== i && <small className="muted">Surplus de {d.servings - baseServings(d, household)} part(s) hors budget.</small>}
                </li>
              )
            })}
          </ol>

          {report && <WeekBalance report={report} ingredients={ingredientMap} />}

          <section className="cake-line">
            <h2>🍰 Gâteau de la semaine</h2>
            {cakes.length === 0 ? (
              <p className="muted small">Pas de gâteau tant qu’il n’y a aucune fiche. <Link to="/gateaux/nouveau">Ajouter un gâteau</Link></p>
            ) : menu.no_cake ? (
              <p>Pas de gâteau cette semaine. <button className="link" onClick={() => persist({ ...menu, no_cake: false, cake_recipe_id: nextCake({ ...menu, cake_recipe_id: null }, recipes, ingredientMap, pantry, history, settings.equipment, settings.avoided_foods) })}>En proposer un</button></p>
            ) : (() => {
              const c = menu.cake_recipe_id ? byId.get(menu.cake_recipe_id) : undefined
              const parts = menu.cake_servings ?? c?.servings ?? 8
              return (
                <>
                  {c ? (
                    <Link to={`/recette/${c.id}`} className="day-recipe">
                      <Illustration recipe={c} size="thumb" />
                      <span><b>{c.title}</b><br /><span className="small muted">{parts} parts · {formatEuro(recipeCost(c, ingredientMap, parts, settings.price_coefficient).total)}{c.pinned ? ' · 📌' : ''}</span></span>
                    </Link>
                  ) : <p className="muted">Aucun gâteau choisi.</p>}
                  <div className="day-actions">
                    <span className="portions">
                      <button className="round small" onClick={() => persist({ ...menu, cake_servings: Math.max(2, parts - 1) })}>−</button>
                      <b>{parts}</b> parts
                      <button className="round small" onClick={() => persist({ ...menu, cake_servings: parts + 1 })}>+</button>
                    </span>
                    <button className="link small" onClick={() => persist({ ...menu, cake_recipe_id: nextCake(menu, recipes, ingredientMap, pantry, history, settings.equipment, settings.avoided_foods), cake_servings: null })}>🔄 Changer</button>
                    <button className="link small" onClick={() => setPicking(-1)}>Choisir</button>
                    <button className="link small" onClick={() => persist({ ...menu, no_cake: true, cake_recipe_id: null })}>Pas de gâteau</button>
                  </div>
                </>
              )
            })()}
          </section>

          {budget && budget.real.lines.length > 0 && (
            <details className="cost-details">
              <summary>Détail du coût ({budget.real.lines.length} produits)</summary>
              <ul className="price-list">
                {budget.real.lines.map((l) => (
                  <li key={l.ingredient.id}>
                    <span>{l.ingredient.name}<br /><small className="muted">
                      besoin {formatQuantity(Math.round(l.need), l.ingredient.unit, l.ingredient)}
                      {l.fromPantry > 0 && <> · {formatQuantity(Math.round(l.fromPantry), l.ingredient.unit, l.ingredient)} au frigo</>}
                      {l.packs !== null && <> · {l.packs} × {l.ingredient.pack_label}</>}
                    </small></span>
                    <span className="price">{formatEuro(l.cost)}</span>
                  </li>
                ))}
              </ul>
              {menu.status === 'brouillon'
                ? <p className="muted small">Valide le menu pour obtenir la liste de courses à cocher en magasin.</p>
                : <p className="small"><Link to={`/courses?semaine=${week}`}>Voir la liste de courses →</Link></p>}
            </details>
          )}

          <div className="actions">
            <span className="regen">
              <button className="btn ghost" onClick={() => generate()}>🔄 Régénérer la semaine</button>
              <button className="help-btn" aria-label="Aide : régénérer la semaine" aria-expanded={regenHelp} onClick={() => setRegenHelp((v) => !v)}>?</button>
            </span>
            {menu.status === 'brouillon'
              ? <button className="btn" onClick={validate}>Valider le menu</button>
              : <Link className="btn" to={`/courses?semaine=${week}`}>🛒 Liste de courses</Link>}
          </div>
          {regenHelp && (
            <div className="modal-backdrop" onClick={() => setRegenHelp(false)}>
              <div className="modal" role="dialog" aria-modal="true" aria-label="Régénérer la semaine" onClick={(e) => e.stopPropagation()}>
                <h3>🔄 Régénérer la semaine</h3>
                <p>Compose une nouvelle semaine : plats variés (aliments, féculents, cuisines), équilibrés (protéines, fibres, légumes, poisson, légumes secs), aux kcal de chacun, sous l’objectif de budget dès qu’un menu équilibré y tient, et jamais au-dessus du plafond. Les plats verrouillés 🔒 (et les recettes épinglées 📌) sont gardés, et les soirs où l’on mange dehors 🍽️ restent sans plat.</p>
                <div className="actions"><button className="btn" onClick={() => setRegenHelp(false)}>Compris</button></div>
              </div>
            </div>
          )}
        </>
      )}

      {picking !== null && menu && (
        <Picker
          title={picking === -1 ? 'Choisir le gâteau' : `Choisir le plat de ${DAY_NAMES[picking].toLowerCase()}`}
          items={picking === -1 ? cakes : recipes.filter((r) => isEligible(r, opts, ingredientMap))}
          ingredients={ingredientMap}
          onClose={() => setPicking(null)}
          onPick={(r) => {
            if (picking === -1) persist({ ...menu, cake_recipe_id: r.id, cake_servings: null, no_cake: false })
            else updateDay(picking, { recipe_id: r.id, locked: true })
            setPicking(null)
          }}
          neighbours={picking >= 0 ? [menu.days[picking - 1]?.recipe_id, menu.days[picking + 1]?.recipe_id].map((x) => (x ? byId.get(x)?.family : null)) : []}
          recent={history.recentRecipeIds}
        />
      )}
    </div>
  )
}

/** kcal du jour par personne (déjeuner + dîner), ou de l'assiette du soir. */
function KcalLine({ info, names }: { info: DayInfo; names: string[] | null }) {
  const f = (n: number) => Math.round(n).toLocaleString('fr-FR')
  const dinner = info.dinner
  if (!dinner) return null
  if (!names) return <><br /><span className="small muted">🔥 {f(dinner.kcal[0])} kcal par part</span></>
  const full = info.total.every((t) => t !== null)
  return (
    <><br /><span className="small kcal-line">🔥 {full ? 'Midi + soir' : 'Ce soir'} :{names.map((n, k) => (
      <span key={k}>{k > 0 && ' ·'} {names.length > 1 && <b>{n}</b>} {f(full ? info.total[k]! : dinner.kcal[k])} kcal</span>
    ))}</span></>
  )
}

function Picker({ title, items, onPick, onClose, neighbours, recent, ingredients }: {
  title: string; items: Recipe[]; onPick: (r: Recipe) => void; onClose: () => void; neighbours: (string | null | undefined)[]; recent: Set<string>
  ingredients: Map<string, Ingredient>
}) {
  const [q, setQ] = useState('')
  const [cat, setCat] = useState<Category | 'liked' | null>(null)
  const nq = normalize(q)
  const cats = (Object.keys(CATEGORY_LABEL) as Category[]).filter((c) => items.some((r) => r.category === c))
  const likedCount = items.filter((r) => r.liked).length
  const matches = items.filter((r) => !nq || normalize(r.title).includes(nq))
  const list = matches
    .filter((r) => !cat || (cat === 'liked' ? r.liked : r.category === cat))
    .sort((a, b) => Number(b.liked) - Number(a.liked) || a.title.localeCompare(b.title, 'fr'))
  // Sans filtre : la liste est rangée par catégorie, avec un titre pour chacune
  const groups: { key: string; title: string | null; recipes: Recipe[] }[] = !cat && cats.length > 1
    ? [...cats.map((c) => ({ key: c, title: `${CATEGORY_ICON[c]} ${CATEGORY_LABEL[c]}`, recipes: list.filter((r) => r.category === c) })),
      { key: 'autre', title: 'Autres', recipes: list.filter((r) => !r.category) }].filter((g) => g.recipes.length > 0)
    : [{ key: 'tout', title: null, recipes: list }]
  const count = (c: Category | 'liked') => matches.filter((r) => (c === 'liked' ? r.liked : r.category === c)).length
  return (
    <div className="sheet" role="dialog" aria-label={title}>
      <div className="sheet-head">
        <h2>{title}</h2>
        <button className="link" onClick={onClose}>Fermer</button>
      </div>
      <input className="search" type="search" autoFocus placeholder="Chercher…" value={q} onChange={(e) => setQ(e.target.value)} />
      {(cats.length > 1 || likedCount > 0) && (
        <div className="chips scroll picker-chips">
          <button className={`chip ${!cat ? 'on' : ''}`} onClick={() => setCat(null)}>Tout</button>
          {cats.length > 1 && cats.map((c) => (
            <button key={c} className={`chip ${cat === c ? 'on' : ''}`} onClick={() => setCat(cat === c ? null : c)}>{CATEGORY_ICON[c]} {CATEGORY_LABEL[c]} ({count(c)})</button>
          ))}
          {likedCount > 0 && <button className={`chip ${cat === 'liked' ? 'on' : ''}`} onClick={() => setCat(cat === 'liked' ? null : 'liked')}>♥ Likées ({count('liked')})</button>}
        </div>
      )}
      {list.length === 0 && <p className="muted small">Aucune recette ne correspond.</p>}
      {groups.map((g) => (
        <section key={g.key}>
          {g.title && <h3 className="picker-group">{g.title} <span className="muted small">({g.recipes.length})</span></h3>}
          <ul className="price-list">
            {g.recipes.map((r) => (
              <li key={r.id} onClick={() => onPick(r)}>
                <span>{r.liked && '♥ '}{r.title}<br /><small className="muted">
                  {familyLabel(r.family)} · {Math.round(recipeNutrition(r, ingredients).kcal)} kcal par portion
                  {r.family && neighbours.includes(r.family) && <span className="warn"> · même famille que la veille ou le lendemain</span>}
                  {recent.has(r.id) && <span className="warn"> · servi ces 4 dernières semaines</span>}
                </small></span>
              </li>
            ))}
          </ul>
        </section>
      ))}
    </div>
  )
}
