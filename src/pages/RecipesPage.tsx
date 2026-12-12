import { useMemo, useState } from 'react'
import { Link } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { RecipeCard } from '../components/RecipeCard'
import { currentSeason, recipeCost } from '../lib/quantities'
import { normalize } from '../lib/parser'
import { CATEGORY_LABEL, SEASON_LABEL } from '../lib/meta'
import type { Category } from '../lib/types'

type Sort = 'titre' | 'cout' | 'temps'

export function RecipesPage({ favorites = false }: { favorites?: boolean }) {
  const { recipes, ingredientMap, settings, loading, error } = useData()
  const [q, setQ] = useState('')
  const [cat, setCat] = useState<Category | null>(null)
  const [seasonal, setSeasonal] = useState(false)
  const [sort, setSort] = useState<Sort>('titre')
  const [flag, setFlag] = useState<'all' | 'liked' | 'pinned'>('all')
  const season = currentSeason()

  const list = useMemo(() => {
    const nq = normalize(q)
    const items = recipes
      .filter((r) => r.kind === 'recette')
      .filter((r) => (favorites ? r.liked || r.pinned : true))
      .filter((r) => (flag === 'liked' ? r.liked : flag === 'pinned' ? r.pinned : true))
      .filter((r) => !cat || r.category === cat)
      .filter((r) => !seasonal || r.seasons.includes(season))
      .filter((r) => {
        if (!nq) return true
        const hay = normalize([r.title, r.family, r.starch, ...r.ingredients.map((i) => (i.ingredient_id ? ingredientMap.get(i.ingredient_id)?.name : i.name) ?? '')].join(' '))
        return nq.split(' ').every((w) => hay.includes(w))
      })
      .map((r) => ({ r, cost: recipeCost(r, ingredientMap, r.servings, settings.price_coefficient).total, time: (r.prep_min ?? 0) + (r.cook_min ?? 0) }))
    items.sort((a, b) => (sort === 'cout' ? a.cost - b.cost : sort === 'temps' ? a.time - b.time : a.r.title.localeCompare(b.r.title, 'fr')))
    if (favorites) items.sort((a, b) => Number(b.r.pinned) - Number(a.r.pinned))
    return items.map((x) => x.r)
  }, [recipes, ingredientMap, settings, q, cat, seasonal, sort, flag, favorites, season])

  return (
    <div className="page">
      <header className="page-head">
        <h1>{favorites ? 'Favoris' : 'Recettes'}</h1>
        <span className="muted">{list.length} fiche{list.length > 1 ? 's' : ''}</span>
      </header>
      <input className="search" type="search" placeholder="Chercher une recette, un ingrédient…" value={q} onChange={(e) => setQ(e.target.value)} />
      <div className="chips scroll">
        <button className={`chip ${!cat ? 'on' : ''}`} onClick={() => setCat(null)}>Tout</button>
        {(Object.keys(CATEGORY_LABEL) as Category[]).map((c) => (
          <button key={c} className={`chip ${cat === c ? 'on' : ''}`} onClick={() => setCat(cat === c ? null : c)}>{CATEGORY_LABEL[c]}</button>
        ))}
        <button className={`chip ${seasonal ? 'on' : ''}`} onClick={() => setSeasonal(!seasonal)}>De saison ({SEASON_LABEL[season].toLowerCase()})</button>
        {favorites ? (
          <>
            <button className={`chip ${flag === 'liked' ? 'on' : ''}`} onClick={() => setFlag(flag === 'liked' ? 'all' : 'liked')}>♥ Likées</button>
            <button className={`chip ${flag === 'pinned' ? 'on' : ''}`} onClick={() => setFlag(flag === 'pinned' ? 'all' : 'pinned')}>📌 Épinglées</button>
          </>
        ) : null}
      </div>
      <div className="sort">
        Trier :
        <select value={sort} onChange={(e) => setSort(e.target.value as Sort)}>
          <option value="titre">par nom</option>
          <option value="cout">les moins chères</option>
          <option value="temps">les plus rapides</option>
        </select>
      </div>
      {error && <p className="error">Impossible de charger les données : {error}</p>}
      {loading ? <p className="muted">Chargement…</p> : list.length === 0 ? (
        <div className="empty">
          {favorites ? <p>Aucun favori pour l’instant. Touche ♡ sur une fiche pour la mettre de côté, ou 📌 pour l’imposer dans le prochain menu.</p>
            : <p>Aucune recette ne correspond. <Link to="/nouvelle">Ajouter une recette</Link></p>}
        </div>
      ) : (
        <div className="cards">{list.map((r) => <RecipeCard key={r.id} recipe={r} />)}</div>
      )}
    </div>
  )
}
