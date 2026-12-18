import type { Ingredient, QtyUnit, Recipe, RecipeIngredient } from './types'
import { effectiveUnit, scaleQuantity } from './quantities'
import { foodGroupOf, guessFoodGroup, normalizeText, type FoodGroup } from './foods'
import seed from '../seed/seed.json'

// ---------------------------------------------------------------------------
// Valeurs nutritionnelles
// ---------------------------------------------------------------------------
// Chaque ingrédient du catalogue porte ses apports pour 100 g (100 ml s'il se mesure en ml),
// d'après la table Ciqual de l'ANSES, tels qu'il est pesé dans les fiches : féculents et
// légumineuses secs, viande et poisson crus, boîtes égouttées (unit_weight = poids égoutté).
//
// D'où viennent les valeurs d'une ligne de recette, dans l'ordre :
//   1. « catalogue » : les colonnes de l'ingrédient dans la base ;
//   2. « reference » : les données de départ embarquées dans l'app (même id), quand la base
//      n'a pas encore reçu les colonnes nutrition ;
//   3. « estimate » : une estimation d'après le groupe d'aliments (ingrédient ajouté à la main
//      sans valeurs, ou ligne en texte libre). Ces lignes sont signalées.

/** Apports d'une portion (ou d'une quantité donnée). */
export interface Nutrition {
  kcal: number
  protein: number
  carbs: number
  fat: number
  fiber: number
}

export const ZERO: Nutrition = Object.freeze({ kcal: 0, protein: 0, carbs: 0, fat: 0, fiber: 0 })

export function addNutrition(a: Nutrition, b: Nutrition): Nutrition {
  return { kcal: a.kcal + b.kcal, protein: a.protein + b.protein, carbs: a.carbs + b.carbs, fat: a.fat + b.fat, fiber: a.fiber + b.fiber }
}

export function scaleNutrition(a: Nutrition, k: number): Nutrition {
  return { kcal: a.kcal * k, protein: a.protein * k, carbs: a.carbs * k, fat: a.fat * k, fiber: a.fiber * k }
}

/** Part de l'énergie apportée par les protéines, les glucides et les lipides (en %). */
export function energyShares(n: Nutrition): { protein: number; carbs: number; fat: number } {
  const e = n.protein * 4 + n.carbs * 4 + n.fat * 9
  if (e <= 0) return { protein: 0, carbs: 0, fat: 0 }
  return { protein: (n.protein * 4 * 100) / e, carbs: (n.carbs * 4 * 100) / e, fat: (n.fat * 9 * 100) / e }
}

export interface FoodValues {
  /** apports pour 100 g (ou 100 ml) */
  per100: Nutrition
  /** poids d'une pièce en g (boîtes : poids égoutté), si connu */
  unitWeight: number | null
  group: FoodGroup | null
  source: 'catalogue' | 'reference' | 'estimate'
}

const num = (v: unknown): number | null => (v === null || v === undefined || v === '' || Number.isNaN(Number(v)) ? null : Number(v))

export function hasNutrition(ing: Ingredient | null | undefined): boolean {
  return !!ing && num(ing.kcal) !== null
}

const REFERENCE = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))

function fromRow(ing: Ingredient): Nutrition {
  return { kcal: num(ing.kcal) ?? 0, protein: num(ing.protein_g) ?? 0, carbs: num(ing.carbs_g) ?? 0, fat: num(ing.fat_g) ?? 0, fiber: num(ing.fiber_g) ?? 0 }
}

// Estimations par groupe d'aliments : [kcal, protéines, glucides, lipides, fibres] pour 100 g,
// et poids d'une pièce par défaut. Valeurs moyennes Ciqual du groupe.
type Row = [number, number, number, number, number]
const GROUP_VALUES: Record<FoodGroup, { per100: Row; piece: number }> = {
  'viande-rouge': { per100: [160, 20, 0, 9, 0], piece: 150 },
  volaille: { per100: [140, 20, 0, 6.5, 0], piece: 150 },
  porc: { per100: [180, 19, 0, 11.5, 0], piece: 150 },
  charcuterie: { per100: [270, 16, 1, 22.5, 0], piece: 100 },
  'poisson-maigre': { per100: [85, 18.5, 0, 1, 0], piece: 120 },
  'poisson-gras': { per100: [190, 20, 0, 12, 0], piece: 120 },
  'fruits-de-mer': { per100: [85, 17, 1, 1.5, 0], piece: 20 },
  oeuf: { per100: [140, 12.5, 0.5, 10, 0], piece: 55 },
  legumineuse: { per100: [330, 23, 48, 2, 15], piece: 250 },
  soja: { per100: [140, 13, 2, 8.5, 1.5], piece: 200 },
  legume: { per100: [30, 1.5, 4.5, 0.3, 2.3], piece: 150 },
  fruit: { per100: [55, 0.7, 12, 0.3, 2.2], piece: 140 },
  feculent: { per100: [355, 11, 72, 1.5, 3], piece: 250 },
  'cereale-complete': { per100: [345, 12, 64, 2.5, 9], piece: 250 },
  fromage: { per100: [350, 24, 1, 28, 0], piece: 150 },
  laitier: { per100: [60, 3.3, 4.8, 3, 0], piece: 125 },
  'matiere-grasse': { per100: [740, 0.5, 1, 82, 0], piece: 250 },
  oleagineux: { per100: [600, 20, 14, 50, 8], piece: 30 },
  condiment: { per100: [100, 3, 12, 4, 1.5], piece: 30 },
  epice: { per100: [300, 12, 45, 10, 25], piece: 5 },
  herbe: { per100: [40, 3, 5, 0.6, 3.5], piece: 30 },
  sucre: { per100: [390, 1, 95, 1, 0], piece: 10 },
  boisson: { per100: [60, 0.3, 3, 0, 0], piece: 330 },
}
const UNKNOWN: Row = [120, 5, 15, 4, 2]

// Cas fréquents mal servis par la moyenne de leur groupe (texte sans accents, en minuscules).
const NAME_VALUES: [RegExp, Row, number?][] = [
  [/pomme de terre|pommes de terre|patate/, [80, 2, 17, 0.1, 1.8], 150],
  [/gnocchi/, [150, 3.5, 32, 0.5, 2]],
  [/\bpain\b|baguette/, [260, 9, 50, 1.5, 3.5], 250],
  [/tortilla|wrap|pita/, [300, 8.5, 50, 7, 3], 40],
  [/pate (brisee|feuilletee|sablee)|pate a (tarte|pizza)/, [390, 6, 42, 22, 2], 230],
  [/(pois chiches?|haricots?|lentilles?|flageolets?).*(boite|cuit|conserve)|(boite|conserve).*(pois chiche|haricot|lentille)/, [130, 8, 16, 1.5, 6], 250],
  [/huile/, [820, 0, 0, 91, 0]],
  [/creme|lait de coco/, [180, 2, 3, 18, 0]],
  [/\bolives?\b/, [155, 1, 1, 16, 3]],
  [/pesto/, [450, 5, 5, 45, 1.5]],
  [/bouillon/, [250, 10, 25, 12, 0], 10],
  [/concentre/, [80, 4, 13, 0.5, 3.5]],
  [/sauce soja/, [60, 8, 5, 0.5, 0]],
  [/chocolat/, [540, 7, 45, 34, 10]],
  [/\bmiel\b/, [320, 0.5, 80, 0, 0]],
  [/\bvin\b/, [70, 0.1, 1.5, 0, 0]],
]

// Poids d'une pièce quand le catalogue ne le donne pas.
const PIECE_WEIGHTS: [RegExp, number][] = [
  [/oignon/, 120], [/echalote/, 30], [/\bail\b|gousse/, 5], [/citron vert/, 40], [/citron/, 60], [/\boeufs?\b/, 55],
  [/tomates? cerises?/, 15], [/tomate/, 120], [/carotte/, 100], [/courgette/, 250], [/aubergine/, 300], [/poireau/, 200],
  [/pomme de terre|pommes de terre/, 150], [/pomme|poire|orange/, 150], [/banane/, 120], [/avocat/, 150],
  [/botte|bouquet|persil|coriandre|basilic|ciboulette|menthe|aneth/, 30], [/cube/, 10], [/tranche/, 40], [/feuille/, 0.2],
]

function rowToNutrition(r: Row): Nutrition {
  return { kcal: r[0], protein: r[1], carbs: r[2], fat: r[3], fiber: r[4] }
}

/** Poids égoutté ou poids d'une pièce lu dans le libellé du paquet (« boîte de 400 g (265 g égouttés) »). */
function weightFromLabel(label: string | null | undefined): number | null {
  if (!label) return null
  const drained = label.match(/(\d+(?:[.,]\d+)?)\s*g\s*égoutt/i)
  if (drained) return Number(drained[1].replace(',', '.'))
  const plain = label.match(/(?:de|d’|d')\s*(\d+(?:[.,]\d+)?)\s*g\b/i)
  return plain ? Number(plain[1].replace(',', '.')) : null
}

function estimateValues(name: string, group: FoodGroup | null): { per100: Nutrition; piece: number } {
  const n = normalizeText(name)
  for (const [re, row, piece] of NAME_VALUES) {
    if (re.test(n)) return { per100: rowToNutrition(row), piece: piece ?? (group ? GROUP_VALUES[group].piece : 100) }
  }
  if (group) return { per100: rowToNutrition(GROUP_VALUES[group].per100), piece: GROUP_VALUES[group].piece }
  return { per100: rowToNutrition(UNKNOWN), piece: 100 }
}

function pieceWeightByName(name: string): number | null {
  const n = normalizeText(name)
  for (const [re, w] of PIECE_WEIGHTS) if (re.test(n)) return w
  return null
}

const cache = new WeakMap<Ingredient, FoodValues>()

/** Valeurs d'un ingrédient du catalogue (base, puis données de départ, puis estimation). */
export function ingredientValues(ing: Ingredient): FoodValues {
  const hit = cache.get(ing)
  if (hit) return hit
  const ref = REFERENCE.get(ing.id)
  const group = foodGroupOf({ ...ing, food_group: ing.food_group ?? ref?.food_group ?? null })
  let out: FoodValues
  if (hasNutrition(ing)) {
    out = { per100: fromRow(ing), unitWeight: num(ing.unit_weight) ?? num(ref?.unit_weight) ?? null, group, source: 'catalogue' }
  } else if (ref && hasNutrition(ref)) {
    out = { per100: fromRow(ref), unitWeight: num(ref.unit_weight), group, source: 'reference' }
  } else {
    const e = estimateValues(`${ing.name} ${ing.id.replace(/-/g, ' ')}`, group)
    out = { per100: e.per100, unitWeight: null, group, source: 'estimate' }
  }
  if (out.unitWeight === null && ing.unit === 'piece') {
    out.unitWeight = num(ing.piece_weight) ?? weightFromLabel(ing.pack_label) ?? pieceWeightByName(ing.name) ?? estimateValues(ing.name, group).piece
  }
  cache.set(ing, out)
  return out
}

/** Valeurs estimées d'une ligne en texte libre (« 200 g de quinoa »). */
export function freeTextValues(name: string): FoodValues {
  const group = guessFoodGroup(name)
  const e = estimateValues(name, group)
  return { per100: e.per100, unitWeight: pieceWeightByName(name) ?? e.piece, group, source: 'estimate' }
}

// ---------------------------------------------------------------------------
// Lignes de recette
// ---------------------------------------------------------------------------

/** Convertit une quantité (dans l'unité de la ligne) en grammes, ou en ml pour un liquide. */
function toGrams(qty: number, unit: QtyUnit, ing: Ingredient | undefined, values: FoodValues): number {
  const cc = num(ing?.grams_per_cc) ?? 5
  switch (unit) {
    case 'qs': return 0
    case 'g': case 'ml': return qty
    case 'cc': return qty * cc
    case 'cs': return qty * cc * 3
    case 'pincee': return qty * 0.5
    case 'piece': {
      // Ingrédient compté en grammes mais ligne en pièces (« 2 carottes ») : poids d'une pièce.
      const w = values.unitWeight ?? (ing ? pieceWeightByName(ing.name) : null) ?? 100
      return qty * w
    }
  }
}

/**
 * Quantité d'une ligne en grammes (ou ml : les valeurs sont alors pour 100 ml).
 * `ratio` = portions voulues / portions de la fiche. `rounded` : mêmes arrondis que l'affichage
 * (pièces à l'unité, grammes à 5 ou 10 g près…), sinon proportionnel exact.
 */
export function ingredientGrams(ri: Pick<RecipeIngredient, 'quantity' | 'unit'> & { name?: string | null }, ing: Ingredient | null | undefined, ratio = 1, rounded = false): number {
  if (ri.quantity === null) return 0
  const values = ing ? ingredientValues(ing) : freeTextValues(ri.name ?? '')
  const unit = effectiveUnit(ri as RecipeIngredient, ing ?? null)
  const qty = rounded ? scaleQuantity(ri.quantity, unit, ratio, !!ing?.is_seasoning, unit === 'piece' ? values.unitWeight : null) : ri.quantity * ratio
  if (qty === null) return 0
  return toGrams(qty, unit, ing ?? undefined, values)
}

/** Apports d'une quantité (g ou ml) d'un aliment. */
export function nutritionOf(grams: number, ing: Ingredient | FoodValues): Nutrition {
  const per100 = 'per100' in ing ? ing.per100 : ingredientValues(ing).per100
  return scaleNutrition(per100, grams / 100)
}

export interface RecipeLine {
  ingredientId: string | null
  name: string
  grams: number
  group: FoodGroup | null
  nutrition: Nutrition
  source: FoodValues['source']
}

/** Détail des lignes d'une recette pour `servings` portions. */
export function recipeLines(
  recipe: Pick<Recipe, 'ingredients' | 'servings'>, ingredients: Map<string, Ingredient>,
  servings = recipe.servings, rounded = false,
): RecipeLine[] {
  const ratio = servings / (recipe.servings || 4)
  const out: RecipeLine[] = []
  for (const ri of recipe.ingredients) {
    const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
    const name = ing?.name ?? ri.name?.trim() ?? ''
    if (!ing && !name) continue
    const values = ing ? ingredientValues(ing) : freeTextValues(name)
    const grams = ingredientGrams({ quantity: ri.quantity, unit: ri.unit, name }, ing, ratio, rounded)
    out.push({ ingredientId: ing?.id ?? null, name, grams, group: values.group, nutrition: nutritionOf(grams, values), source: values.source })
  }
  return out
}

export interface RecipeNutrition extends Nutrition {
  /** lignes dont les apports sont estimés (ingrédient sans valeurs, texte libre) */
  estimated: string[]
  /** ancien nom de `estimated` */
  missing: string[]
  /** part des kcal qui vient d'estimations (0 à 1) */
  estimatedShare: number
}

/**
 * Apports PAR PORTION d'une recette préparée pour `servings` portions.
 * Sans arrondi, le résultat par portion ne dépend pas de `servings` ; avec `rounded`,
 * il suit les quantités affichées (une pièce arrondie au-dessus compte).
 */
export function recipeNutrition(
  recipe: Pick<Recipe, 'ingredients' | 'servings'>, ingredients: Map<string, Ingredient>,
  servings = recipe.servings, opts: { rounded?: boolean } = {},
): RecipeNutrition {
  const lines = recipeLines(recipe, ingredients, servings, !!opts.rounded)
  let total: Nutrition = ZERO
  let estimatedKcal = 0
  const estimated: string[] = []
  for (const l of lines) {
    total = addNutrition(total, l.nutrition)
    if (l.source === 'estimate' && l.grams > 0) {
      estimated.push(l.name)
      estimatedKcal += l.nutrition.kcal
    }
  }
  const per = servings > 0 ? servings : recipe.servings || 4
  const n = scaleNutrition(total, 1 / per)
  return { ...n, estimated, missing: estimated, estimatedShare: total.kcal > 0 ? estimatedKcal / total.kcal : 0 }
}

/** Groupes d'aliments (colonne food_group), avec leur libellé. */
export const FOOD_GROUPS: Record<FoodGroup, string> = {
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

export function formatKcal(n: number): string {
  return `${Math.round(n).toLocaleString('fr-FR')} kcal`
}

export function formatGrams(n: number): string {
  return n >= 10 ? `${Math.round(n)} g` : `${(Math.round(n * 10) / 10).toLocaleString('fr-FR')} g`
}
