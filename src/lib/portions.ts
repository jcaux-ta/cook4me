import type { Ingredient, Recipe } from './types'
import { FACTOR_MAX, FACTOR_MIN, householdNeeds, householdSize, portionFit, type Needs, type Person, type PortionFit } from './needs'
import { recipeNutrition, scaleNutrition } from './nutrition'

// ---------------------------------------------------------------------------
// Portions ajustées aux besoins du foyer
// ---------------------------------------------------------------------------
// Un jour du menu compte des « parts » (1 par personne et par repas : 2 personnes × dîner +
// déjeuner du lendemain = 4 parts). Quand les besoins sont réglés, chaque part du foyer vaut
// `factor` portions de la fiche, pour que le repas moyen apporte exactement les kcal visées.
// Les invités ont une part d'adulte moyen (2 100 kcal par jour).

/** Besoins de la journée d'un adulte moyen (invités). */
export const GUEST_KCAL = 2100

export interface PortionScale {
  /** personnes du foyer */
  household: number
  needs: Needs
  /** portions de la fiche par part du foyer */
  factor(recipe: Recipe): number
  /** portions de la fiche par part d'invité */
  guestFactor(recipe: Recipe): number
}

export const NO_SCALE: PortionScale = {
  household: 2,
  needs: householdNeeds([]),
  factor: () => 1,
  guestFactor: () => 1,
}

/**
 * Facteur de portion d'une recette pour un repas visé de `target` kcal, en tenant compte des
 * arrondis des quantités pour `parts` parts (le jour type : le foyer au dîner et le lendemain midi).
 * Sans arrondi, facteur = cible / kcal d'une portion ; avec, on corrige jusqu'à tomber au plus près.
 */
export function fitRecipe(
  recipe: Pick<Recipe, 'ingredients' | 'servings'>, ingredients: Map<string, Ingredient>, target: number | null, parts: number,
  kcalPerPortion = recipeNutrition(recipe, ingredients).kcal,
): PortionFit {
  const raw = portionFit(kcalPerPortion, target)
  if (!target || !(kcalPerPortion > 0)) return raw
  let f = raw.factor
  let best: PortionFit = raw
  let bestErr = Infinity
  const tried = new Set<number>()
  for (let it = 0; it < 5; it++) {
    const key = Math.round(f * 1000)
    if (tried.has(key)) break
    tried.add(key)
    const n = recipeNutrition(recipe, ingredients, parts * f, { rounded: true })
    const gap = (n.kcal * f - target) / target
    if (Math.abs(gap) < bestErr) {
      bestErr = Math.abs(gap)
      best = { factor: f, clamped: f <= FACTOR_MIN + 1e-9 || f >= FACTOR_MAX - 1e-9, gap, plate: scaleNutrition(n, f) }
    }
    if (bestErr < 0.005) break
    f = Math.min(FACTOR_MAX, Math.max(FACTOR_MIN, f / (1 + gap)))
  }
  return best
}

export function makePortionScale(
  people: Person[] | null | undefined, share: number | undefined, adjust: boolean | undefined, ingredients: Map<string, Ingredient>,
): PortionScale {
  const needs = householdNeeds(people, share, adjust ?? true)
  const household = householdSize(people)
  if (!needs.adjust) return { household, needs, factor: () => 1, guestFactor: () => 1 }
  const guestMeal = (GUEST_KCAL * needs.share) / 2
  const cache = new Map<string, { f: number; g: number }>()
  const get = (r: Recipe) => {
    if (r.kind !== 'recette') return { f: 1, g: 1 }
    const key = `${r.id}|${r.updated_at}|${r.ingredients.length}`
    let v = cache.get(key)
    if (!v) {
      const kcal = recipeNutrition(r, ingredients).kcal
      v = { f: fitRecipe(r, ingredients, needs.average, household * 2, kcal).factor, g: portionFit(kcal, guestMeal).factor }
      cache.set(key, v)
    }
    return v
  }
  return { household, needs, factor: (r) => get(r).f, guestFactor: (r) => get(r).g }
}
