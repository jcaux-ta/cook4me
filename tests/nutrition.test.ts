import { describe, expect, it } from 'vitest'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'
import { ingredientGrams, recipeNutrition } from '../src/lib/nutrition'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const recipes = seed.recipes.map((r) => ({ ...r, servings: 4, ingredients: r.ingredients.map((it, position) => ({ ...it, position, name: null })) })) as unknown as Recipe[]

describe('nutrition', () => {
  it('chaque ingrédient de départ a ses valeurs', () => {
    for (const i of ings.values()) {
      expect(i.kcal, i.id).not.toBeNull()
      expect(i.food_group, i.id).toBeTruthy()
      if (i.unit === 'piece') expect(i.unit_weight, i.id).not.toBeNull()
    }
  })

  it('convertit les unités en grammes', () => {
    expect(ingredientGrams({ quantity: 2, unit: 'cs' }, ings.get('huile-olive'))).toBe(30)
    expect(ingredientGrams({ quantity: 2, unit: null }, ings.get('oeuf'))).toBe(110)
    expect(ingredientGrams({ quantity: 1, unit: 'cc' }, ings.get('cumin'))).toBe(2)
    expect(ingredientGrams({ quantity: null, unit: 'qs' }, ings.get('sel'))).toBe(0)
  })

  it('calcule les apports par portion et signale les manques', () => {
    const r = { servings: 4, ingredients: [
      { position: 0, ingredient_id: 'riz', name: null, quantity: 300, unit: null, note: null },
      { position: 1, ingredient_id: null, name: 'Sauce maison', quantity: 1, unit: 'cs', note: null },
    ] } as Pick<Recipe, 'servings' | 'ingredients'>
    const n = recipeNutrition(r, ings)
    expect(n.kcal).toBe(Math.round((300 * 3.55) / 4))
    expect(n.missing).toEqual(['Sauce maison'])
  })

  it('toutes les recettes de départ ont des apports plausibles pour un plat complet', () => {
    for (const r of recipes) {
      const n = recipeNutrition(r, ings)
      expect(n.missing, r.title).toEqual([])
      expect(n.kcal, r.title).toBeGreaterThan(300)
      expect(n.kcal, r.title).toBeLessThan(1150)
      expect(n.protein, r.title).toBeGreaterThan(10)
    }
  })
})
