import { Link } from 'react-router-dom'
import type { Recipe } from '../lib/types'
import { Illustration } from './Illustration'
import { FlagButtons } from './FlagButtons'
import { formatEuro, formatMinutes, recipeCost } from '../lib/quantities'
import { CATEGORY_LABEL, familyLabel } from '../lib/meta'
import { useData } from '../data/DataContext'

export function RecipeCard({ recipe }: { recipe: Recipe }) {
  const { ingredientMap, settings } = useData()
  const cost = recipeCost(recipe, ingredientMap, recipe.servings, settings.price_coefficient)
  const time = (recipe.prep_min ?? 0) + (recipe.cook_min ?? 0) + (recipe.rest_min ?? 0)
  return (
    <Link to={`/recette/${recipe.id}`} className="card">
      <Illustration recipe={recipe} size="thumb" />
      <div className="card-body">
        <h3>{recipe.title}</h3>
        <p className="meta">
          {recipe.category && <span className={`tag cat-${recipe.category}`}>{CATEGORY_LABEL[recipe.category]}</span>}
          {recipe.kind === 'gateau' ? <span>{recipe.servings} parts{recipe.mold_size ? ` · ${recipe.mold_size}` : ''}</span> : <span>{familyLabel(recipe.family)}</span>}
        </p>
        <p className="meta">
          <span>⏱ {formatMinutes(time)}</span>
          <span>💶 {formatEuro(cost.total)}</span>
          {recipe.kind === 'recette' && recipe.lunchbox && <span title="Boîte à lunch">🥡</span>}
          {recipe.owner === 'other' && <span title="Ajoutée par un autre foyer">🌍</span>}
        </p>
      </div>
      <FlagButtons recipe={recipe} />
    </Link>
  )
}
