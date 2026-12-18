import { describe, expect, it } from 'vitest'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'
import { FACTOR_MAX, FACTOR_MIN, estimateKcal, householdNeeds, householdSize, personShares, portionFit } from '../src/lib/needs'
import { fitRecipe, makePortionScale } from '../src/lib/portions'
import { recipeNutrition } from '../src/lib/nutrition'
import { inferFlavor } from '../src/lib/flavors'
import { recipeFeatures } from '../src/lib/planner/features'
import { fiberPerDay } from '../src/lib/planner/targets'
import { scaleQuantity } from '../src/lib/quantities'
import { DEFAULT_SETTINGS, historyFrom, planOptions, readSetting, type Settings } from '../src/lib/store'
import { emptyWeek, type Menu } from '../src/lib/menu'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false, updated_at: 'x',
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]

describe('besoins', () => {
  it('estime les besoins (Mifflin-St Jeor × activité)', () => {
    // 10 × 75 + 6,25 × 180 − 5 × 30 + 5 = 1 730 ; × 1,6 = 2 768
    expect(estimateKcal({ sex: 'h', age: 30, height: 180, weight: 75, activity: 1.6 })).toBe(2770)
    // 10 × 60 + 6,25 × 165 − 5 × 40 − 161 = 1 270,25 ; × 1,4 = 1 778
    expect(estimateKcal({ sex: 'f', age: 40, height: 165, weight: 60, activity: 1.4 })).toBe(1780)
    expect(estimateKcal({ sex: 'f', age: 40, height: 165, activity: 1.4 })).toBeNull()
  })

  it('répartit les besoins entre les repas et les personnes', () => {
    const n = householdNeeds([{ name: 'A', kcal: 2400 }, { name: 'B', kcal: 1600 }], 0.65)
    expect(n.perMeal).toEqual([780, 520])
    expect(n.average).toBe(650)
    expect(personShares(n)).toEqual([1.2, 0.8])
    expect(householdSize(n.people)).toBe(2)
    expect(householdSize([])).toBe(2)
    expect(householdNeeds([]).adjust).toBe(false)
  })

  it('borne le facteur de portion', () => {
    expect(portionFit(500, 650).factor).toBeCloseTo(1.3, 9)
    expect(portionFit(300, 1000)).toMatchObject({ factor: FACTOR_MAX, clamped: true })
    expect(portionFit(1000, 400)).toMatchObject({ factor: FACTOR_MIN, clamped: true })
    expect(portionFit(500, null).factor).toBe(1)
  })

  it('vise moins de fibres pour les petits besoins, sans descendre sous 25 g', () => {
    expect(fiberPerDay(householdNeeds([]))).toBe(30)
    expect(fiberPerDay(householdNeeds([{ name: 'A', kcal: 1500 }]))).toBe(25)
    expect(fiberPerDay(householdNeeds([{ name: 'A', kcal: 2600 }]))).toBe(30)
  })
})

describe('portions ajustées', () => {
  it('tombe à moins de 2 % des kcal visées avec les quantités arrondies, pour presque toutes les recettes', () => {
    for (const target of [520, 650, 800]) {
      const errors = base.map((r) => {
        const fit = fitRecipe(r, ings, target, 4)
        if (fit.clamped) return 0
        return Math.abs((recipeNutrition(r, ings, 4 * fit.factor, { rounded: true }).kcal * fit.factor) / target - 1)
      }).sort((a, b) => a - b)
      expect(errors[Math.floor(errors.length * 0.5)], `médiane, ${target} kcal`).toBeLessThan(0.01)
      expect(errors[Math.floor(errors.length * 0.9)], `9 recettes sur 10, ${target} kcal`).toBeLessThan(0.03)
    }
  })

  it('le menu, les courses et l’algorithme utilisent le même facteur', () => {
    const people = [{ name: 'A', kcal: 2500 }, { name: 'B', kcal: 1900 }]
    const scale = makePortionScale(people, 0.65, true, ings)
    const needs = householdNeeds(people, 0.65)
    for (const r of base.slice(0, 40)) expect(scale.factor(r)).toBeCloseTo(recipeFeatures(r, ings, needs, 'hiver').fit.factor, 9)
    const off = makePortionScale(people, 0.65, false, ings)
    expect(off.factor(base[0])).toBe(1)
    expect(off.household).toBe(2)
  })

  it('arrondit les grosses pièces au quart et les moyennes au demi', () => {
    expect(scaleQuantity(1, 'piece', 1.23, false, 265)).toBe(1.25) // boîte de pois chiches
    expect(scaleQuantity(1, 'piece', 1.6, false, 150)).toBe(1.5) // avocat
    expect(scaleQuantity(4, 'piece', 1.23, false, 55)).toBe(5) // œufs : unité supérieure
    expect(scaleQuantity(1, 'piece', 0.1, false, 230)).toBe(0.25) // jamais 0
  })
})

describe('saveurs', () => {
  const flavor = (title: string, ids: string[] = []) => inferFlavor({
    title, family: null, ingredients: ids.map((id, position) => ({ position, ingredient_id: id, name: null, quantity: 1, unit: null, note: null })),
  } as unknown as Recipe, ings)
  it('reconnaît la cuisine d’un plat', () => {
    expect(flavor('Curry de pois chiches et épinards')).toBe('indienne')
    expect(flavor('Tacos de bœuf, salsa de maïs')).toBe('mexicaine')
    expect(flavor('Risotto aux champignons')).toBe('italienne')
    expect(flavor('Blanquette de veau')).toBe('francaise')
  })
  it('chaque recette de départ a une cuisine', () => {
    for (const r of base) expect(flavor(r.title, r.ingredients.map((i) => i.ingredient_id!).filter(Boolean)), r.title).toBeTruthy()
  })
})

describe('réglages et historique', () => {
  it('lit les réglages selon leur type', () => {
    const s: Settings = { ...DEFAULT_SETTINGS, menu_mix: { ...DEFAULT_SETTINGS.menu_mix } }
    readSetting(s, 'budget_cap', '95')
    readSetting(s, 'people', [{ name: 'A', kcal: 2000 }])
    readSetting(s, 'adjust_portions', false)
    readSetting(s, 'menu_mix', { poisson: 3 })
    readSetting(s, 'avoided_foods', 'pas une liste')
    readSetting(s, 'equipment', null)
    expect(s.budget_cap).toBe(95)
    expect(s.people).toEqual([{ name: 'A', kcal: 2000 }])
    expect(s.adjust_portions).toBe(false)
    expect(s.menu_mix).toEqual({ viande: 3, poisson: 3, vegetarien: 2 })
    expect(s.avoided_foods).toEqual([])
    expect(s.equipment).toBeNull()
    expect(planOptions(s)).toMatchObject({ budgetCap: 95, people: [{ name: 'A', kcal: 2000 }], adjustPortions: false })
  })

  it('sait il y a combien de semaines une recette est passée, et le plat du dimanche d’avant', () => {
    const menuOf = (ws: string, ids: string[]): Menu => ({
      week_start: ws, cake_recipe_id: null, no_cake: true, cake_servings: null, status: 'valide',
      days: emptyWeek(ws).map((d, i) => ({ ...d, recipe_id: ids[i] ?? null })),
    })
    const h = historyFrom([menuOf('2026-12-07', ['a', 'b', 'c', 'd', 'e', 'f', 'g']), menuOf('2026-11-23', ['a', 'x'])], '2026-12-14')
    expect(h.weeksAgo!.get('a')).toBe(1)
    expect(h.weeksAgo!.get('x')).toBe(3)
    expect(h.previousSunday?.recipe_id).toBe('g')
    expect(h.recentRecipeIds.has('x')).toBe(true)
    expect(historyFrom([menuOf('2026-11-30', ['a'])], '2026-12-14').previousSunday).toBeNull()
  })
})
