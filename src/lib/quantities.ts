import type { Ingredient, QtyUnit, Recipe, RecipeIngredient } from './types'

/** Exposant appliqué au sel et aux épices : ils augmentent un peu moins vite que le reste. */
export const SEASONING_EXPONENT = 0.8

const EPS = 1e-9

export function effectiveUnit(ri: RecipeIngredient, ing?: Ingredient | null): QtyUnit {
  return ri.unit ?? ing?.unit ?? 'piece'
}

/**
 * Recalcule une quantité pour un nouveau nombre de portions, avec des arrondis pratiques :
 * - pièces (œufs, oignons, gousses…) : à l'unité supérieure (au demi si la fiche en prévoit un demi) ;
 * - grosses pièces qui se partagent (boîte, rouleau de pâte, chou, concombre… : `pieceGrams` ≥ 200 g) :
 *   au quart le plus proche, et pièces moyennes (avocat, oignon, boîte de thon… : ≥ 100 g) au demi
 *   le plus proche, pour que les portions ajustées restent justes ;
 * - grammes et millilitres : à 5 près jusqu'à 50, à 10 près au-delà ;
 * - cuillères : à la demi-cuillère ; pincées : à l'unité ;
 * - sel et épices : facteur ratio^0,8.
 */
export function scaleQuantity(qty: number | null, unit: QtyUnit, ratio: number, seasoning = false, pieceGrams: number | null = null): number | null {
  if (qty === null || unit === 'qs') return null
  if (Math.abs(ratio - 1) < EPS) return qty
  const factor = seasoning || unit === 'pincee' ? Math.pow(ratio, SEASONING_EXPONENT) : ratio
  const x = qty * factor
  switch (unit) {
    case 'pincee':
      return Math.max(1, Math.round(x))
    case 'cs':
    case 'cc':
      return Math.max(0.5, Math.round(x * 2) / 2)
    case 'piece':
      if (pieceGrams !== null && pieceGrams >= BIG_PIECE_GRAMS && !seasoning) return Math.max(0.25, Math.round(x * 4) / 4)
      if (pieceGrams !== null && pieceGrams >= MEDIUM_PIECE_GRAMS && !seasoning) return Math.max(0.5, Math.round(x * 2) / 2)
      if (qty < 1 || (seasoning && qty % 1 !== 0)) return Math.max(0.5, Math.ceil(x * 2 - EPS) / 2)
      return Math.max(1, Math.ceil(x - EPS))
    case 'g':
    case 'ml':
      if (x <= 50) return Math.max(5, Math.round(x / 5) * 5)
      return Math.round(x / 10) * 10
  }
}

/** Au-delà de ce poids, une pièce se partage (boîte, rouleau de pâte, chou…) : arrondi au quart. */
export const BIG_PIECE_GRAMS = 200
/** Pièce moyenne (avocat, oignon, boîte de thon…) : arrondi au demi. */
export const MEDIUM_PIECE_GRAMS = 100

/** Poids d'une pièce de l'ingrédient (g), s'il est connu. */
export function pieceGramsOf(ing: Ingredient | null | undefined): number | null {
  if (!ing || ing.unit !== 'piece') return null
  const w = ing.unit_weight ?? ing.piece_weight
  return w !== null && w !== undefined && Number(w) > 0 ? Number(w) : null
}

export function scaleRecipeIngredient(ri: RecipeIngredient, ing: Ingredient | undefined, ratio: number): number | null {
  return scaleQuantity(ri.quantity, effectiveUnit(ri, ing), ratio, !!ing?.is_seasoning, pieceGramsOf(ing))
}

/** Quantité exprimée dans l'unité de base de l'ingrédient (g, ml ou pièce), pour le coût et les courses. */
export function toBaseAmount(qty: number | null, unit: QtyUnit, ing: Ingredient): number {
  if (qty === null) return 0
  const cc = ing.grams_per_cc ?? 5
  switch (unit) {
    case 'qs': return 0
    case 'pincee': return ing.unit === 'piece' ? 0 : qty * 0.5
    case 'cc': return ing.unit === 'piece' ? 0 : qty * cc
    case 'cs': return ing.unit === 'piece' ? 0 : qty * cc * 3
    case 'g': case 'ml': case 'piece': return qty
  }
}

export function ingredientCost(base: number, ing: Ingredient, coefficient = 1): number | null {
  if (ing.price === null || ing.price === undefined) return null
  const raw = ing.unit === 'piece' ? base * ing.price : (base / 1000) * ing.price
  return raw * coefficient
}

export interface CostBreakdown {
  /** Ingrédients principaux */
  main: number
  /** Produits de base (huile, sel, épices…), comptés à part */
  staples: number
  total: number
  perServing: number
  /** Ingrédients sans prix connu (non comptés) */
  unknown: string[]
}

export function recipeCost(
  recipe: Pick<Recipe, 'ingredients' | 'servings'>,
  ingredients: Map<string, Ingredient>,
  servings = recipe.servings,
  coefficient = 1,
): CostBreakdown {
  const ratio = servings / (recipe.servings || 4)
  let main = 0
  let staples = 0
  const unknown: string[] = []
  for (const ri of recipe.ingredients) {
    const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
    if (!ing) {
      if (ri.name) unknown.push(ri.name)
      continue
    }
    const unit = effectiveUnit(ri, ing)
    const qty = scaleQuantity(ri.quantity, unit, ratio, ing.is_seasoning, pieceGramsOf(ing))
    const cost = ingredientCost(toBaseAmount(qty, unit, ing), ing, coefficient)
    if (cost === null) { unknown.push(ing.name); continue }
    if (ing.is_staple) staples += cost
    else main += cost
  }
  const total = main + staples
  return { main, staples, total, perServing: servings ? total / servings : 0, unknown }
}

// ---------------------------------------------------------------------------
// Affichage
// ---------------------------------------------------------------------------

const FRACTIONS: Record<string, string> = { '0.25': '¼', '0.5': '½', '0.75': '¾' }

export function formatNumber(n: number): string {
  const whole = Math.floor(n + EPS)
  const frac = Math.round((n - whole) * 100) / 100
  const f = FRACTIONS[String(frac)]
  if (f) return whole ? `${whole} ${f}` : f
  if (Number.isInteger(n)) return String(n)
  return (Math.round(n * 10) / 10).toString().replace('.', ',')
}

export function formatQuantity(qty: number | null, unit: QtyUnit, ing?: Ingredient | null): string {
  if (unit === 'qs' || qty === null) return 'selon le goût'
  switch (unit) {
    case 'pincee': return qty <= 1 ? '1 pincée' : `${formatNumber(qty)} pincées`
    case 'cs': return `${formatNumber(qty)} c. à soupe`
    case 'cc': return `${formatNumber(qty)} c. à café`
    case 'g': return qty >= 1000 ? `${formatNumber(qty / 1000)} kg` : `${formatNumber(qty)} g`
    case 'ml':
      if (qty >= 1000) return `${formatNumber(qty / 1000)} L`
      if (qty >= 50 && qty % 10 === 0) return `${formatNumber(qty / 10)} cl`
      return `${formatNumber(qty)} ml`
    case 'piece': {
      const label = qty > 1 ? ing?.piece_plural : ing?.piece_singular
      return label ? `${formatNumber(qty)} ${label}` : formatNumber(qty)
    }
  }
}

/**
 * Format d'achat quand on achète à l'unité un contenant précis (boîte de conserve…) :
 * « 3 boîtes de 400 g (250 g égouttés) » plutôt que « 3 boîtes ». null si le libellé
 * n'apprend rien de plus (botte, rouleau, pièce…).
 */
export function formatPacks(count: number, ing: Ingredient): string | null {
  const label = ing.pack_label?.trim()
  const one = ing.piece_singular
  if (!label || !one || !label.toLowerCase().startsWith(one.toLowerCase() + ' ')) return null
  const rest = label.slice(one.length).trim()
  return rest ? `${formatQuantity(count, 'piece', ing)} ${rest}` : null
}

export function ingredientDisplayName(ri: RecipeIngredient, ing: Ingredient | undefined, qty: number | null): string {
  if (!ing) return ri.name ? ri.name.charAt(0).toUpperCase() + ri.name.slice(1) : '?'
  const unit = effectiveUnit(ri, ing)
  if (unit === 'piece' && !ing.piece_singular && qty !== null && qty > 1 && ing.plural_name) return ing.plural_name
  return ing.name
}

export function formatEuro(n: number): string {
  return n.toLocaleString('fr-FR', { style: 'currency', currency: 'EUR', minimumFractionDigits: 2, maximumFractionDigits: 2 })
}

export function formatMinutes(min: number | null | undefined): string {
  if (!min) return '–'
  if (min < 60) return `${min} min`
  const h = Math.floor(min / 60)
  const m = min % 60
  return m ? `${h} h ${String(m).padStart(2, '0')}` : `${h} h`
}

/** Note sur le plat quand on change beaucoup les portions. Les temps de cuisson ne changent pas. */
export function vesselNote(vessel: string | null, baseServings: number, servings: number, unit = 'portions'): string | null {
  const ratio = servings / baseServings
  if (!vessel) return null
  if (ratio > 1.25) return `Pour ${servings} ${unit}, prends un contenant plus grand que : ${vessel} (ou deux). Les temps de cuisson ne changent pas.`
  if (ratio < 0.75) return `Pour ${servings} ${unit}, un contenant plus petit que : ${vessel} suffit. Surveille la cuisson, les temps ne changent pas.`
  return null
}

export function currentSeason(d = new Date()): 'printemps' | 'ete' | 'automne' | 'hiver' {
  const m = d.getMonth() + 1
  if (m === 12 || m <= 2) return 'hiver'
  if (m <= 5) return 'printemps'
  if (m <= 8) return 'ete'
  return 'automne'
}
