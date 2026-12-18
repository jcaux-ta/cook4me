import { useState } from 'react'
import { Link, useNavigate, useParams, useSearchParams } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { usePortionScale } from '../data/usePlan'
import { recipeAvoidedBy } from '../lib/avoid'
import { energyShares, recipeNutrition } from '../lib/nutrition'
import { personShares } from '../lib/needs'
import { Illustration } from '../components/Illustration'
import { FlagButtons } from '../components/FlagButtons'
import { ServingsPicker } from '../components/ServingsPicker'
import {
  effectiveUnit, formatEuro, formatMinutes, formatQuantity, ingredientDisplayName,
  recipeCost, scaleRecipeIngredient, vesselNote, currentSeason,
} from '../lib/quantities'
import { CATEGORY_LABEL, SEASON_LABEL, canMake, equipmentEmoji, equipmentLabel, familyLabel } from '../lib/meta'

export function RecipeDetailPage() {
  const { id } = useParams()
  const nav = useNavigate()
  const { recipeById, ingredientMap, settings, archiveRecipe, toggleHidden, saveNotes, loading } = useData()
  const recipe = id ? recipeById.get(id) : undefined
  const [notesDraft, setNotesDraft] = useState<string | null>(null)
  const [notesError, setNotesError] = useState<string | null>(null)
  const [servings, setServings] = useState<number | null>(null)
  const [done, setDone] = useState<Set<number>>(new Set())
  const [raw, setRaw] = useState(false)
  const [params] = useSearchParams()
  const scale = usePortionScale()

  if (!recipe) return <div className="page">{loading ? <p className="muted">Chargement…</p> : <p>Fiche introuvable. <Link to="/">Retour</Link></p>}</div>

  const isCake = recipe.kind === 'gateau'
  // Portions ajustées aux besoins : on compte des « parts » (une par personne et par repas) ;
  // chaque part vaut `factor` portions de la fiche. Depuis le menu, on reprend les parts du jour.
  const adjusted = !isCake && scale.needs.adjust && !raw
  const factor = adjusted ? scale.factor(recipe) : 1
  const household = scale.household
  const menuParts = Number(params.get('parts')) || null
  const menuPortions = Number(params.get('portions')) || null
  const n = servings ?? menuParts ?? (isCake ? recipe.servings : adjusted ? household * 2 : recipe.servings)
  const cooked = servings === null && menuPortions && adjusted ? menuPortions : n * factor
  const ratio = cooked / recipe.servings
  const cost = recipeCost(recipe, ingredientMap, cooked, settings.price_coefficient)
  const note = vesselNote(recipe.mold_size ? `moule ${recipe.mold_size}` : recipe.vessel, recipe.servings, cooked, isCake ? 'parts' : 'portions')
  const unit: [string, string] = isCake || adjusted ? ['part', 'parts'] : ['portion', 'portions']
  const avoidedBy = recipeAvoidedBy(recipe, settings.avoided_foods, ingredientMap)
  // Apports d'une part (assiette moyenne) avec les quantités affichées
  const nut = recipeNutrition(recipe, ingredientMap, cooked, { rounded: true })
  const plate = { kcal: nut.kcal * factor, protein: nut.protein * factor, carbs: nut.carbs * factor, fat: nut.fat * factor, fiber: nut.fiber * factor }
  const shares = energyShares(plate)
  const people = adjusted ? scale.needs.people : []
  const parts = adjusted ? personShares(scale.needs) : []
  const g = (x: number) => (x >= 10 ? Math.round(x) : Math.round(x * 10) / 10).toLocaleString('fr-FR')

  const main = recipe.ingredients.filter((ri) => !ri.ingredient_id || !ingredientMap.get(ri.ingredient_id)?.is_staple)
  const staples = recipe.ingredients.filter((ri) => ri.ingredient_id && ingredientMap.get(ri.ingredient_id)?.is_staple)

  const row = (ri: (typeof recipe.ingredients)[number], k: number) => {
    const ing = ri.ingredient_id ? ingredientMap.get(ri.ingredient_id) : undefined
    const qty = scaleRecipeIngredient(ri, ing, ratio)
    return (
      <li key={k}>
        <span className="ing-name">{ingredientDisplayName(ri, ing, qty)}{ri.note && <small className="muted"> · {ri.note}</small>}</span>
        <span className="ing-qty">{formatQuantity(qty, effectiveUnit(ri, ing), ing)}</span>
      </li>
    )
  }

  const archive = async () => {
    if (!confirm(`Supprimer définitivement « ${recipe.title} » ?`)) return
    await archiveRecipe(recipe.id)
    nav(isCake ? '/gateaux' : '/recettes')
  }

  return (
    <article className="page detail">
      <div className="hero-wrap">
        <Illustration recipe={recipe} size="hero" />
        <button className="back" onClick={() => nav(-1)} aria-label="Retour">‹</button>
      </div>
      <h1>{recipe.title}</h1>
      <p className="meta wrap">
        {recipe.category && <span className={`tag cat-${recipe.category}`}>{CATEGORY_LABEL[recipe.category]}</span>}
        {isCake ? <span className="tag">🍰 Gâteau</span> : <span className="tag">{familyLabel(recipe.family)}</span>}
        {isCake && recipe.mold_size && <span className="tag">Moule {recipe.mold_size}</span>}
        {!isCake && recipe.starch && recipe.starch !== 'aucun' && <span className="tag">{recipe.starch}</span>}
        {!isCake && recipe.lunchbox && <span className="tag good">🥡 Boîte à lunch</span>}
        {!isCake && recipe.reheats && <span className="tag good">♨️ Se réchauffe bien</span>}
        {!isCake && recipe.seasons.length < 4 && <span className={`tag ${recipe.seasons.includes(currentSeason()) ? 'good' : ''}`}>{recipe.seasons.map((s) => SEASON_LABEL[s]).join(', ')}</span>}
        {(recipe.equipment ?? []).map((e) => <span key={e} className={`tag ${settings.equipment && !settings.equipment.includes(e) ? 'bad' : ''}`}>{equipmentEmoji(e)} {equipmentLabel(e)}</span>)}
      </p>
      {avoidedBy.length > 0 && (
        <p className="warn small">Contient un aliment évité ({avoidedBy.join(', ')}) : ce plat n’est pas proposé dans vos menus.</p>
      )}
      {recipe.owner === 'other' && <p className="muted small">🌍 Plat ajouté par un autre foyer cook4me. Vos likes, épingles et notes restent à vous.</p>}
      {recipe.owner === 'mine' && recipe.kind === 'recette' && <p className="muted small">🌍 Plat partagé avec les autres foyers cook4me (sauf ceux qui évitent l’un de ses ingrédients). Vos likes et vos notes restent privés.</p>}
      {!canMake(recipe, settings.equipment) && (
        <p className="warn small">Il vous manque : {(recipe.equipment ?? []).filter((e) => !settings.equipment!.includes(e)).map(equipmentLabel).join(', ')}. Cette fiche n’est pas proposée dans les menus.</p>
      )}

      {recipe.hidden && (
        <div className="hidden-note">
          <span>🙈 Fiche masquée : elle n’apparaît plus dans les listes ni dans les menus.</span>
          <button className="btn small" onClick={() => toggleHidden(recipe)}>Ne plus masquer</button>
        </div>
      )}
      <FlagButtons recipe={recipe} big />

      <div className="stats">
        <div><small>Préparation</small><strong>{formatMinutes(recipe.prep_min)}</strong></div>
        <div><small>Cuisson</small><strong>{formatMinutes(recipe.cook_min)}</strong></div>
        {recipe.rest_min ? <div><small>Repos</small><strong>{formatMinutes(recipe.rest_min)}</strong></div> : null}
        <div><small>Coût estimé</small><strong>{formatEuro(cost.total)}</strong><small>{formatEuro(cost.total / n)} / {unit[0]}</small></div>
        {!isCake && plate.kcal > 0 && <div><small>Énergie</small><strong>{Math.round(plate.kcal)} kcal</strong><small>par {unit[0]}</small></div>}
      </div>

      <section>
        <h2>Ingrédients</h2>
        <ServingsPicker value={n} onChange={setServings} base={recipe.servings} unitLabel={unit} shortcuts={isCake ? [6, 8, 10, 12] : [2, 4, 6, 8]} />
        {!isCake && n === household * 2 && <p className="muted small center">{household} {unit[household > 1 ? 1 : 0]} pour le dîner, {household} pour le déjeuner du lendemain.</p>}
        {adjusted && Math.abs(factor - 1) > 0.005 && (
          <p className="note small">
            🔥 Quantités ajustées à vos besoins : ×{factor.toLocaleString('fr-FR', { maximumFractionDigits: 2 })} la fiche, pour {Math.round(plate.kcal)} kcal par part.
            {people.length > 1 && <> Chacun se sert sa part : {people.map((p, i) => `${p.name} ${parts[i].toLocaleString('fr-FR', { maximumFractionDigits: 2 })}`).join(', ')}.</>}
            {' '}<button className="link small" onClick={() => { setRaw(true); setServings(null) }}>Voir les quantités de la fiche</button>
          </p>
        )}
        {raw && scale.needs.adjust && !isCake && <p className="muted small">Quantités de la fiche. <button className="link small" onClick={() => { setRaw(false); setServings(null) }}>Ajuster à nos besoins</button></p>}
        <ul className="ingredients">{main.map(row)}</ul>
        {staples.length > 0 && (
          <>
            <h3 className="sub">Produits de base</h3>
            <ul className="ingredients staples">{staples.map(row)}</ul>
          </>
        )}
        <p className="cost-line">
          Ingrédients {formatEuro(cost.main)} + produits de base {formatEuro(cost.staples)}
          {settings.price_coefficient !== 1 && <> · prix ajustés ×{settings.price_coefficient.toLocaleString('fr-FR')}</>}
        </p>
        {cost.unknown.length > 0 && <p className="warn small">Sans prix, non compté : {cost.unknown.join(', ')}. <Link to="/prix">Renseigner les prix</Link></p>}
        {ratio !== 1 && <p className="muted small">Quantités arrondies : petites pièces à l’unité supérieure, boîtes et grosses pièces au quart près, grammes à 5 ou 10 g près, sel et épices un peu moins augmentés. Les temps de cuisson ne changent pas.</p>}
        {note && <p className="note">🍲 {note}</p>}
      </section>

      {!isCake && plate.kcal > 0 && (
        <section>
          <h2>Apports par {unit[0]}</h2>
          <div className="stats nutrition">
            <div><small>Énergie</small><strong>{Math.round(plate.kcal)}</strong><small>kcal</small></div>
            <div><small>Protéines</small><strong>{g(plate.protein)} g</strong><small>{Math.round(shares.protein)} % de l’énergie</small></div>
            <div><small>Glucides</small><strong>{g(plate.carbs)} g</strong><small>{Math.round(shares.carbs)} %</small></div>
            <div><small>Lipides</small><strong>{g(plate.fat)} g</strong><small>{Math.round(shares.fat)} %</small></div>
            <div><small>Fibres</small><strong>{g(plate.fiber)} g</strong></div>
          </div>
          {people.length > 1 && <p className="small">Assiette de chacun : {people.map((p, i) => `${p.name} ${Math.round(plate.kcal * parts[i]).toLocaleString('fr-FR')} kcal`).join(' · ')}.</p>}
          <p className="muted small">
            Valeurs nutritionnelles Ciqual (ANSES), calculées sur les quantités ci-dessus.
            {nut.estimated.length > 0 && <> Estimées pour : {nut.estimated.join(', ')}.</>}
          </p>
        </section>
      )}

      <section>
        <h2>Étapes</h2>
        {recipe.vessel && <p className="muted small">Ustensile : {recipe.vessel}</p>}
        <ol className="steps">
          {recipe.steps.map((s, i) => (
            <li key={i} className={done.has(i) ? 'done' : ''} onClick={() => setDone((d) => { const x = new Set(d); if (x.has(i)) x.delete(i); else x.add(i); return x })}>{s}</li>
          ))}
        </ol>
      </section>

      {recipe.tips && (
        <section>
          <h2>Astuces</h2>
          <p className="notes">💡 {recipe.tips}</p>
        </section>
      )}

      {notesDraft !== null ? (
        <section>
          <h2>Nos notes</h2>
          <textarea rows={3} value={notesDraft} onChange={(e) => setNotesDraft(e.target.value)} placeholder="Ajouter du citron, doubler l’ail…" autoFocus />
          {notesError && <p className="error small">{notesError}</p>}
          <div className="actions">
            <button className="btn" onClick={() => saveNotes(recipe, notesDraft.trim() || null).then(() => setNotesDraft(null), (e) => setNotesError(String(e?.message ?? e)))}>Enregistrer</button>
            <button className="btn ghost" onClick={() => { setNotesDraft(null); setNotesError(null) }}>Annuler</button>
          </div>
        </section>
      ) : recipe.notes ? (
        <section>
          <h2>Nos notes</h2>
          <p className="notes">{recipe.notes}</p>
          {!recipe.editable && <button className="link small" onClick={() => setNotesDraft(recipe.notes ?? '')}>Modifier nos notes</button>}
        </section>
      ) : null}

      <div className="actions">
        {recipe.editable
          ? <Link className="btn" to={`/recette/${recipe.id}/modifier`}>Modifier la fiche</Link>
          : !recipe.notes && notesDraft === null && <button className="btn" onClick={() => setNotesDraft('')}>📝 Ajouter nos notes</button>}
        <button className="btn ghost" onClick={() => toggleHidden(recipe)}>{recipe.hidden ? 'Ne plus masquer' : '🙈 Masquer (ne nous plaît pas)'}</button>
        {recipe.editable && !recipe.is_seed && <button className="btn ghost danger" onClick={archive}>Supprimer</button>}
      </div>
    </article>
  )
}
