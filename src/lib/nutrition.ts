import type { Ingredient, Recipe, RecipeIngredient } from './types'
import { effectiveUnit, toBaseAmount } from './quantities'

/** Apports par portion (ou pour la quantité demandée). */
export interface Nutrition {
  kcal: number
  protein: number
  carbs: number
  fat: number
  fiber: number
}

export interface RecipeNutrition extends Nutrition {
  /** Lignes sans données nutritionnelles (ignorées dans le total) : id de l'ingrédient ou nom libre. */
  missing: string[]
}

const ZERO: Nutrition = { kcal: 0, protein: 0, carbs: 0, fat: 0, fiber: 0 }

export function hasNutrition(ing: Ingredient | null | undefined): ing is Ingredient {
  return !!ing && ing.kcal !== null && ing.kcal !== undefined
}

/**
 * Quantité d'une ligne de recette en grammes (ou millilitres pour un liquide, les valeurs étant
 * données pour 100 ml), pour la fiche telle qu'écrite (sans changer les portions).
 * Pièces : nombre × unit_weight (poids égoutté pour les boîtes). 0 si inconnu ou « quantité suffisante ».
 */
export function ingredientGrams(ri: Pick<RecipeIngredient, 'quantity' | 'unit'>, ing: Ingredient | null | undefined, ratio = 1): number {
  if (!ing || ri.quantity === null) return 0
  const unit = effectiveUnit(ri as RecipeIngredient, ing)
  if (unit === 'qs') return 0
  if (ing.unit === 'piece') {
    if (unit === 'g' || unit === 'ml') return ri.quantity * ratio
    if (unit !== 'piece') return 0
    return ri.quantity * ratio * (ing.unit_weight ?? 0)
  }
  return toBaseAmount(ri.quantity, unit, ing) * ratio
}

/** Apports d'une quantité en grammes (ou ml) d'un ingrédient. */
export function nutritionOf(grams: number, ing: Ingredient): Nutrition {
  const f = grams / 100
  return {
    kcal: (ing.kcal ?? 0) * f,
    protein: (ing.protein_g ?? 0) * f,
    carbs: (ing.carbs_g ?? 0) * f,
    fat: (ing.fat_g ?? 0) * f,
    fiber: (ing.fiber_g ?? 0) * f,
  }
}

const add = (a: Nutrition, b: Nutrition): Nutrition => ({
  kcal: a.kcal + b.kcal, protein: a.protein + b.protein, carbs: a.carbs + b.carbs, fat: a.fat + b.fat, fiber: a.fiber + b.fiber,
})

/**
 * Apports d'une recette PAR PORTION. `servings` ne change pas le résultat par portion
 * (on mange toujours une portion) ; il est accepté pour la symétrie avec recipeCost.
 * Les ingrédients sans données sont ignorés et listés dans `missing`.
 */
export function recipeNutrition(
  recipe: Pick<Recipe, 'ingredients' | 'servings'>,
  ingredients: Map<string, Ingredient>,
  _servings = recipe.servings,
): RecipeNutrition {
  let total = ZERO
  const missing: string[] = []
  for (const ri of recipe.ingredients) {
    const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
    if (!hasNutrition(ing)) {
      if (ri.quantity !== null && ri.unit !== 'qs') missing.push(ri.ingredient_id ?? ri.name ?? '?')
      continue
    }
    total = add(total, nutritionOf(ingredientGrams(ri, ing), ing))
  }
  const per = recipe.servings || 4
  return {
    kcal: Math.round(total.kcal / per),
    protein: Math.round((total.protein / per) * 10) / 10,
    carbs: Math.round((total.carbs / per) * 10) / 10,
    fat: Math.round((total.fat / per) * 10) / 10,
    fiber: Math.round((total.fiber / per) * 10) / 10,
    missing,
  }
}

/** Groupes d'aliments (colonne food_group), pour varier les menus. */
export const FOOD_GROUPS: Record<string, string> = {
  'viande-rouge': 'Viande rouge',
  volaille: 'Volaille',
  porc: 'Porc',
  charcuterie: 'Charcuterie',
  'poisson-maigre': 'Poisson maigre',
  'poisson-gras': 'Poisson gras',
  'fruits-de-mer': 'Fruits de mer',
  oeuf: 'Œufs',
  legumineuse: 'Légumineuses',
  soja: 'Soja (tofu, tempeh…)',
  legume: 'Légumes',
  fruit: 'Fruits',
  feculent: 'Féculents',
  'cereale-complete': 'Céréales complètes',
  fromage: 'Fromages',
  laitier: 'Lait',
  'matiere-grasse': 'Matières grasses',
  oleagineux: 'Oléagineux et graines',
  condiment: 'Condiments',
  epice: 'Épices',
  herbe: 'Herbes',
  sucre: 'Produits sucrés',
  boisson: 'Boissons',
}
