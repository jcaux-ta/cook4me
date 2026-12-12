import { useState } from 'react'
import type { Recipe } from '../lib/types'
import { useData } from '../data/DataContext'

export function FlagButtons({ recipe, big = false }: { recipe: Recipe; big?: boolean }) {
  const { toggleLike, togglePin } = useData()
  const [err, setErr] = useState<string | null>(null)
  const run = (fn: () => Promise<void>) => (e: React.MouseEvent) => {
    e.preventDefault()
    e.stopPropagation()
    fn().catch((x) => setErr(String(x?.message ?? x)))
  }
  return (
    <div className={`flags ${big ? 'big' : ''}`}>
      <button type="button" className={`flag like ${recipe.liked ? 'on' : ''}`} aria-pressed={recipe.liked}
        title={recipe.liked ? 'Retirer des favoris' : 'Mettre de côté'} onClick={run(() => toggleLike(recipe))}>
        {recipe.liked ? '♥' : '♡'}{big && <span>{recipe.liked ? 'Likée' : 'Liker'}</span>}
      </button>
      <button type="button" className={`flag pin ${recipe.pinned ? 'on' : ''}`} aria-pressed={recipe.pinned}
        title={recipe.pinned ? 'Ne plus imposer' : 'Imposer dans le prochain menu'} onClick={run(() => togglePin(recipe))}>
        📌{big && <span>{recipe.pinned ? 'Imposée au prochain menu' : 'Épingler'}</span>}
      </button>
      {err && <span className="error small">{err}</span>}
    </div>
  )
}
