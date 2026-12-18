import { useMemo, useState } from 'react'
import { useData } from '../data/DataContext'
import { AVOID_GROUPS, GROUP_PREFIX, avoidedLabel, isRecipeAllowed } from '../lib/avoid'
import { ProductInput } from './ProductInput'

/** Réglage « Aliments évités » : groupes (porc, poisson, gluten…) et ingrédients précis. */
export function AvoidedFoodsSettings() {
  const { settings, saveSetting, recipeById, avoidedSharedCount, ingredients, ingredientMap } = useData()
  const [text, setText] = useState('')
  const avoided = settings.avoided_foods
  const set = new Set(avoided)
  const save = (list: string[]) => saveSetting('avoided_foods', [...new Set(list)])
  const toggleGroup = (id: string) => {
    const key = GROUP_PREFIX + id
    save(set.has(key) ? avoided.filter((x) => x !== key) : [...avoided, key])
  }
  const singles = avoided.filter((x) => !x.startsWith(GROUP_PREFIX))
  const excluded = useMemo(() => {
    if (!avoided.length) return { dishes: 0, cakes: 0 }
    let dishes = 0
    let cakes = 0
    // toutes les fiches, y compris les plats d'autres foyers déjà retirés de la bibliothèque
    for (const r of recipeById.values()) {
      if (r.archived || isRecipeAllowed(r, avoided, ingredientMap)) continue
      if (r.kind === 'gateau') cakes++
      else dishes++
    }
    return { dishes, cakes }
  }, [recipeById, avoided, ingredientMap])

  return (
    <section>
      <h2>Aliments évités</h2>
      <p className="muted small">Un plat qui en contient n’est jamais proposé dans le menu, ni un gâteau, et les plats ajoutés par d’autres foyers qui en contiennent n’apparaissent pas dans vos recettes. Les sauces et produits qui en cachent (nuoc-mâm, pesto, sauce soja…) sont repérés aussi.</p>
      <div className="chips wrap" role="group" aria-label="Groupes d’aliments">
        {AVOID_GROUPS.map((g) => (
          <button key={g.id} className={`chip ${set.has(GROUP_PREFIX + g.id) ? 'on' : ''}`} aria-pressed={set.has(GROUP_PREFIX + g.id)} onClick={() => toggleGroup(g.id)}>
            {g.emoji} {g.label}
          </button>
        ))}
      </div>
      <label>Un aliment précis
        <ProductInput value={text} onChange={setText} catalogue={ingredients} placeholder="Ex. coriandre, olives, chèvre…"
          onPick={(ing) => { save([...avoided, ing.id]); setText('') }} />
      </label>
      {singles.length > 0 && (
        <div className="chips wrap avoided-list">
          {singles.map((id) => (
            <button key={id} className="chip on" aria-label={`Ne plus éviter ${avoidedLabel(id, ingredientMap)}`} onClick={() => save(avoided.filter((x) => x !== id))}>
              {avoidedLabel(id, ingredientMap)} ✕
            </button>
          ))}
        </div>
      )}
      {avoided.length > 0 && (
        <p className="small">
          {excluded.dishes} plat{excluded.dishes > 1 ? 's' : ''}{excluded.cakes ? ` et ${excluded.cakes} gâteau${excluded.cakes > 1 ? 'x' : ''}` : ''} mis de côté
          {avoidedSharedCount > 0 && `, dont ${avoidedSharedCount} partagé${avoidedSharedCount > 1 ? 's' : ''} par d’autres foyers`}.
        </p>
      )}
    </section>
  )
}
