import type { Category } from '../types'
import type { Needs } from '../needs'

// ---------------------------------------------------------------------------
// Repères nutritionnels utilisés par l'algorithme et le bilan de la semaine
// ---------------------------------------------------------------------------
// Sources : références nutritionnelles de l'ANSES pour l'adulte (protéines 10 à 20 %,
// lipides 35 à 40 %, glucides 40 à 55 % de l'énergie, fibres 30 g/jour) et repères du PNNS 4
// (Santé publique France) : poisson 2 fois par semaine dont 1 poisson gras, légumes secs au
// moins 2 fois par semaine, viande hors volaille limitée à 500 g par semaine, charcuterie à
// 150 g, féculents complets à privilégier, au moins 5 fruits et légumes par jour.
//
// Le menu couvre le déjeuner et le dîner, plus riches en protéines que le petit-déjeuner :
// les fourchettes de macronutriments sont donc un peu décalées vers les protéines.

export const TARGETS = {
  /** % de l'énergie des repas du menu */
  macros: {
    protein: [14, 26] as [number, number],
    carbs: [38, 52] as [number, number],
    fat: [28, 40] as [number, number],
  },
  /** fibres sur la journée (g) ; le menu en apporte sa part (déjeuner + dîner) */
  fiberPerDay: 30,
  /** pour les petits besoins : 14 g pour 1 000 kcal, sans descendre sous 25 g (EFSA) */
  fiberPer1000kcal: 14,
  fiberMinPerDay: 25,
  /** le bilan accepte les fibres à 95 % du repère (les teneurs Ciqual sont des moyennes) */
  fiberTolerance: 0.95,
  /** légumes par repas (g) : 3 des 5 portions de fruits et légumes de la journée sur les 2 repas */
  vegPerMeal: 150,
  vegTolerance: 0.95,
  /** végétaux différents (légumes, fruits, légumineuses, céréales, fruits à coque…) sur la semaine */
  plantsPerWeek: 18,
  /** protéines par repas (g) */
  proteinPerMeal: 20,
  /** repas par semaine et par personne */
  fishMeals: 2,
  fattyFishMeals: 1,
  legumeMeals: 2,
  /** g de viande hors volaille (cuite) et de charcuterie par semaine et par personne */
  redMeatCooked: 500,
  charcuterie: 150,
  /** la viande perd environ un quart de son poids à la cuisson */
  meatCookingYield: 0.75,
  /** seuils pour qu'un plat compte comme « repas de poisson », etc. (g de protéines par portion) */
  fishProtein: 10,
  fattyFishProtein: 8,
  legumeProtein: 5,
  /** part des kcal venant de céréales complètes pour compter comme « féculent complet » */
  wholeGrainShare: 0.15,
  /** objectif de végétaux différents sur les plats de la semaine */
  plants: 22,
}

/** Recettes par semaine et par catégorie (réglable). */
export type CategoryMix = Record<Category, number>
export const DEFAULT_MIX: CategoryMix = { viande: 3, poisson: 2, vegetarien: 2 }

/** Fibres visées sur la journée : 30 g (ANSES), un peu moins pour les petits besoins en énergie. */
export function fiberPerDay(needs: Pick<Needs, 'perMeal' | 'share'> | null | undefined): number {
  if (!needs || !needs.perMeal.length) return TARGETS.fiberPerDay
  const kcalDay = (needs.perMeal.reduce((a, b) => a + b, 0) / needs.perMeal.length) * 2 / needs.share
  return Math.min(TARGETS.fiberPerDay, Math.max(TARGETS.fiberMinPerDay, (TARGETS.fiberPer1000kcal * kcalDay) / 1000))
}
