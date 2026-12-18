import { describe, expect, it } from 'vitest'
import seed from '../src/seed/seed.json'

// Avec une limite de temps sur les dîners de semaine, l'algorithme de menus ne pioche que dans les
// plats rapides : il en faut assez dans chaque catégorie pour équilibrer la semaine.
const quick = seed.recipes.filter((r) => (r.prep_min ?? 0) + (r.cook_min ?? 0) <= 30)
const groupOf = new Map(seed.ingredients.map((i) => [i.id, i.food_group]))
const has = (r: (typeof quick)[number], groups: string[]) => r.ingredients.some((it) => groups.includes(groupOf.get(it.ingredient_id) ?? ''))

describe('recettes rapides (30 min au plus)', () => {
  it('assez de choix dans chaque catégorie', () => {
    expect(quick.length).toBeGreaterThanOrEqual(80)
    for (const c of ['viande', 'poisson', 'vegetarien']) expect(quick.filter((r) => r.category === c).length, c).toBeGreaterThanOrEqual(20)
  })

  it('assez de poisson gras et de légumineuses', () => {
    expect(quick.filter((r) => has(r, ['poisson-gras'])).length).toBeGreaterThanOrEqual(12)
    expect(quick.filter((r) => has(r, ['legumineuse'])).length).toBeGreaterThanOrEqual(30)
  })
})
