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

  it('calcule les apports par portion et signale les valeurs estimées', () => {
    const r = { servings: 4, ingredients: [
      { position: 0, ingredient_id: 'riz', name: null, quantity: 300, unit: null, note: null },
      { position: 1, ingredient_id: null, name: 'Sauce maison', quantity: 1, unit: 'cs', note: null },
    ] } as Pick<Recipe, 'servings' | 'ingredients'>
    const n = recipeNutrition(r, ings)
    const rice = (300 * 3.55) / 4
    // la ligne en texte libre est estimée (et comptée), pas ignorée
    expect(n.estimated).toEqual(['Sauce maison'])
    expect(n.missing).toEqual(['Sauce maison'])
    expect(n.kcal).toBeGreaterThan(rice)
    expect(n.kcal).toBeLessThan(rice + 20)
    expect(n.estimatedShare).toBeGreaterThan(0)
    expect(n.estimatedShare).toBeLessThan(0.1)
  })

  it('suit les quantités affichées quand on arrondit', () => {
    const r = { servings: 4, ingredients: [
      { position: 0, ingredient_id: 'oeuf', name: null, quantity: 4, unit: null, note: null },
      { position: 1, ingredient_id: 'pois-chiches', name: null, quantity: 1, unit: null, note: null },
    ] } as Pick<Recipe, 'servings' | 'ingredients'>
    const exact = recipeNutrition(r, ings, 5)
    const rounded = recipeNutrition(r, ings, 5, { rounded: true })
    // sans arrondi, l'apport par portion ne dépend pas du nombre de portions
    expect(exact.kcal).toBeCloseTo(recipeNutrition(r, ings).kcal, 6)
    // 5 œufs (au lieu de 4,8 : unité supérieure) et 1 ¼ boîte de pois chiches (quart le plus proche)
    const egg = ings.get('oeuf')!
    const chick = ings.get('pois-chiches')!
    const expected = (5 * 55 * egg.kcal! + 1.25 * 265 * chick.kcal!) / 100 / 5
    expect(rounded.kcal).toBeCloseTo(expected, 6)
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
