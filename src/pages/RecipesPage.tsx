import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { RecipeCard } from '../components/RecipeCard'
import { currentSeason, recipeCost } from '../lib/quantities'
import { normalize } from '../lib/parser'
import { CATEGORY_LABEL, SEASON_LABEL } from '../lib/meta'
import type { Category } from '../lib/types'

type Sort = 'titre' | 'cout' | 'temps'
type Mode = 'recettes' | 'favoris' | 'gateaux'

const TITLES: Record<Mode, string> = { recettes: 'Recettes', favoris: 'Favoris', gateaux: 'Gâteaux' }

export function RecipesPage({ mode = 'recettes' }: { mode?: Mode }) {
  const { recipes, ingredientMap, settings, loading, error } = useData()
  const [q, setQ] = useState('')
  const [cat, setCat] = useState<Category | null>(null)
  const [seasonal, setSeasonal] = useState(false)
  const [sort, setSort] = useState<Sort>('titre')
  const [flag, setFlag] = useState<'all' | 'liked' | 'pinned' | 'disliked' | 'hidden'>('all')
  const season = currentSeason()
  const isCakes = mode === 'gateaux'

  const pool = useMemo(() => recipes.filter((r) => (mode === 'favoris' ? true : r.kind === (isCakes ? 'gateau' : 'recette'))), [recipes, mode, isCakes])
  const hiddenCount = pool.filter((r) => r.hidden).length

  const list = useMemo(() => {
    const nq = normalize(q)
    const items = pool
      .filter((r) => (flag === 'hidden' ? r.hidden : !r.hidden))
      .filter((r) => (mode === 'favoris' && flag === 'all' ? r.liked || r.pinned : true))
      .filter((r) => (flag === 'liked' ? r.liked : flag === 'pinned' ? r.pinned : flag === 'disliked' ? r.disliked : true))
      .filter((r) => !cat || r.category === cat)
      .filter((r) => !seasonal || r.seasons.includes(season))
      .filter((r) => {
        if (!nq) return true
        const hay = normalize([r.title, r.family, r.starch, ...r.ingredients.map((i) => (i.ingredient_id ? ingredientMap.get(i.ingredient_id)?.name : i.name) ?? '')].join(' '))
        return nq.split(' ').every((w) => hay.includes(w))
      })
      .map((r) => ({ r, cost: recipeCost(r, ingredientMap, r.servings, settings.price_coefficient).total, time: (r.prep_min ?? 0) + (r.cook_min ?? 0) + (r.rest_min ?? 0) }))
    items.sort((a, b) => (sort === 'cout' ? a.cost - b.cost : sort === 'temps' ? a.time - b.time : a.r.title.localeCompare(b.r.title, 'fr')))
    if (mode === 'favoris') items.sort((a, b) => Number(b.r.pinned) - Number(a.r.pinned))
    return items.map((x) => x.r)
  }, [pool, ingredientMap, settings, q, cat, seasonal, sort, flag, mode, season])

  const toggle = (f: typeof flag) => setFlag(flag === f ? 'all' : f)

  return (
    <div className="page">
      <header className="page-head">
        <h1>{flag === 'hidden' ? `${TITLES[mode]} masqué${isCakes ? 's' : 'es'}` : TITLES[mode]}</h1>
        {isCakes ? <Link className="btn small" to="/gateaux/nouveau">+ Ajouter</Link>
          : mode === 'recettes' ? <Link className="btn small" to="/nouvelle">+ Ajouter</Link>
          : <span className="muted">{list.length} fiche{list.length > 1 ? 's' : ''}</span>}
      </header>
      {(pool.length > 0 || !isCakes) && (
        <>
          <input className="search" type="search" placeholder={isCakes ? 'Chercher un gâteau, un ingrédient…' : 'Chercher une recette, un ingrédient…'} value={q} onChange={(e) => setQ(e.target.value)} />
          <div className="chips scroll">
            <button className={`chip ${flag === 'all' && !cat ? 'on' : ''}`} onClick={() => { setCat(null); setFlag('all') }}>Tout</button>
            {!isCakes && mode === 'recettes' && (Object.keys(CATEGORY_LABEL) as Category[]).map((c) => (
              <button key={c} className={`chip ${cat === c ? 'on' : ''}`} onClick={() => setCat(cat === c ? null : c)}>{CATEGORY_LABEL[c]}</button>
            ))}
            {!isCakes && mode === 'recettes' && <button className={`chip ${seasonal ? 'on' : ''}`} onClick={() => setSeasonal(!seasonal)}>De saison ({SEASON_LABEL[season].toLowerCase()})</button>}
            {(
              <>
                <button className={`chip ${flag === 'liked' ? 'on' : ''}`} onClick={() => toggle('liked')}>♥ Likées</button>
                <button className={`chip ${flag === 'pinned' ? 'on' : ''}`} onClick={() => toggle('pinned')}>📌 Épinglées</button>
              </>
            )}
            <button className={`chip ${flag === 'disliked' ? 'on' : ''}`} onClick={() => toggle('disliked')}>👎 Bof</button>
            {hiddenCount > 0 && <button className={`chip ${flag === 'hidden' ? 'on' : ''}`} onClick={() => toggle('hidden')}>🙈 Masquées ({hiddenCount})</button>}
          </div>
          <div className="sort">
            Trier :
            <select value={sort} onChange={(e) => setSort(e.target.value as Sort)}>
              <option value="titre">par nom</option>
              <option value="cout">les moins chers</option>
              <option value="temps">les plus rapides</option>
            </select>
          </div>
        </>
      )}
      {error && <p className="error">Impossible de charger les données : {error}</p>}
      {flag === 'hidden' && <p className="muted small">Ces fiches n’apparaissent plus dans les listes ni dans les menus. Ouvre-en une et touche « Ne plus masquer » pour la retrouver.</p>}
      {loading ? <p className="muted">Chargement…</p> : list.length === 0 ? (
        <div className="empty">
          {isCakes && pool.length === 0 ? (
            <>
              <p className="big-emoji">🍰</p>
              <p>Aucun gâteau pour l’instant. C’est à vous de remplir cet onglet : à la main, ou en collant une recette trouvée ailleurs.</p>
              <Link className="btn" to="/gateaux/nouveau">Ajouter un gâteau</Link>
            </>
          ) : mode === 'favoris' && flag === 'all' ? (
            <p>Aucun favori pour l’instant. Touche ♡ sur une fiche pour la mettre de côté, ou 📌 pour l’imposer dans le prochain menu.</p>
          ) : (
            <p>Rien ne correspond.{!isCakes && <> <Link to="/nouvelle">Ajouter une recette</Link></>}</p>
          )}
        </div>
      ) : (
        <div className="cards">{list.map((r) => <RecipeCard key={r.id} recipe={r} />)}</div>
      )}
    </div>
  )
}
