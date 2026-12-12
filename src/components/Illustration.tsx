import type { Recipe } from '../lib/types'
import { familyEmoji } from '../lib/meta'

export function Illustration({ recipe, size = 'card' }: { recipe: Pick<Recipe, 'image_url' | 'family' | 'category' | 'title'>; size?: 'card' | 'hero' | 'thumb' }) {
  if (recipe.image_url) return <img className={`illu ${size}`} src={recipe.image_url} alt={recipe.title} loading="lazy" />
  return (
    <div className={`illu ${size} cat-${recipe.category ?? 'gateau'}`} aria-hidden="true">
      <span>{familyEmoji(recipe.family)}</span>
    </div>
  )
}
