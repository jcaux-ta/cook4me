import { it } from 'vitest'
import seed from '../src/seed/seed.json'
import { recipeCost } from '../src/lib/quantities'
import { recipeNutrition } from '../src/lib/nutrition'
it('x', () => {
  const ings = new Map((seed.ingredients as any[]).map((i) => [i.id, i]))
  const rows = seed.recipes.map((r: any, k: number) => { const c = recipeCost({ servings: 4, ingredients: r.ingredients } as any, ings as any); const n = recipeNutrition({ servings: 4, ingredients: r.ingredients } as any, ings as any); return [k, c.total.toFixed(2), n.kcal, n.protein, n.fiber, r.title].join('\t') })
  console.log(rows.join('\n'))
})
