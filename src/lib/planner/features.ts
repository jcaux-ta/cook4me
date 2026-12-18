import type { Category, Ingredient, Recipe } from '../types'
import type { FoodGroup } from '../foods'
import { ZERO, addNutrition, energyShares, recipeLines, recipeNutrition, scaleNutrition, type Nutrition } from '../nutrition'
import { inferFlavor, type Flavor } from '../flavors'
import type { Needs, PortionFit } from '../needs'
import { fitRecipe } from '../portions'
import { TARGETS } from './targets'

// ---------------------------------------------------------------------------
// Ce que l'algorithme sait de chaque recette
// ---------------------------------------------------------------------------
// Tout est déduit des ingrédients et des valeurs nutritionnelles : une recette ajoutée
// à la main est donc traitée comme les autres.

export type ProteinClass =
  | 'volaille' | 'boeuf-veau-agneau' | 'porc' | 'poisson-blanc' | 'poisson-gras'
  | 'fruits-de-mer' | 'oeufs' | 'legumineuses' | 'soja' | 'fromage'

export const PROTEIN_CLASS_LABEL: Record<ProteinClass, string> = {
  volaille: 'volaille', 'boeuf-veau-agneau': 'bœuf, veau ou agneau', porc: 'porc', 'poisson-blanc': 'poisson blanc',
  'poisson-gras': 'poisson gras', 'fruits-de-mer': 'fruits de mer', oeufs: 'œufs', legumineuses: 'légumineuses',
  soja: 'soja', fromage: 'fromage',
}

const CLASS_OF: Partial<Record<FoodGroup, ProteinClass>> = {
  volaille: 'volaille', 'viande-rouge': 'boeuf-veau-agneau', porc: 'porc', charcuterie: 'porc',
  'poisson-maigre': 'poisson-blanc', 'poisson-gras': 'poisson-gras', 'fruits-de-mer': 'fruits-de-mer',
  oeuf: 'oeufs', legumineuse: 'legumineuses', soja: 'soja', fromage: 'fromage',
}

const PLANT_GROUPS = new Set<FoodGroup>(['legume', 'fruit', 'legumineuse', 'cereale-complete', 'feculent', 'oleagineux', 'herbe', 'soja'])

/** Aromates : ils ne comptent pas comme « légume principal » d'un plat. */
const AROMATICS = /^(oignon|echalote|ail|gingembre|citronnelle|celeri$)/

/** Un même aliment sous plusieurs formes (tomates fraîches, concassées, coulis…) : une seule espèce. */
const PLANT_ALIASES: [RegExp, string][] = [
  [/^(tomate|tomates-|coulis-tomate|concentre-tomate)/, 'tomate'],
  [/^oignon/, 'oignon'],
  [/^epinards/, 'epinards'],
  [/^(pates|spaghetti|tagliatelles|coquillettes|lasagnes|nouilles$|udon|orzo|semoule|farine$|chapelure|pate-|pain|tortilla|epeautre|boulgour)/, 'ble'],
  [/^(riz|nouilles-riz)/, 'riz'],
  [/^(pomme-de-terre|gnocchi)/, 'pomme-de-terre'],
  [/^(mais|polenta|maizena)/, 'mais'],
  [/^(sarrasin|galette-sarrasin|soba)/, 'sarrasin'],
  [/^lentilles/, 'lentilles'],
  [/^(pois-chiches|farine-pois-chiche)/, 'pois-chiche'],
  [/^(haricots-(rouges|blancs|noirs)|flageolets)/, 'haricot'],
  [/^(soja|tofu|tempeh|edamame)/, 'soja'],
]

export function plantSpecies(id: string): string {
  for (const [re, s] of PLANT_ALIASES) if (re.test(id)) return s
  return id
}

/** Espèce d'une source de protéines : poulet-filet et poulet-cuisse sont tous deux du poulet. */
export function proteinSpecies(id: string): string {
  if (/^(chair-saucisse|saucisse|merguez)/.test(id)) return 'saucisse'
  if (/^pois-/.test(id)) return id
  if (/^(tofu|tempeh|soja|edamame)/.test(id)) return 'soja'
  if (/^(haricots-(rouges|blancs|noirs)|flageolets)/.test(id)) return 'haricot'
  return id.split('-')[0]
}

/** Grandes familles de féculents, pour ne pas enchaîner deux plats au même féculent. */
const STARCH_CLASS: Record<string, string> = {
  riz: 'riz', 'pâtes': 'ble', nouilles: 'ble', semoule: 'ble', boulgour: 'ble', 'pâte': 'ble', pain: 'ble', tortillas: 'ble', 'épeautre': 'ble',
  'pommes de terre': 'pomme-de-terre', gnocchis: 'pomme-de-terre', 'patate douce': 'patate-douce', polenta: 'mais',
  lentilles: 'legumineuses', haricots: 'legumineuses', 'légumineuses': 'legumineuses', sarrasin: 'sarrasin', orge: 'orge', aucun: 'aucun',
}

export function starchKey(starch: string | null | undefined): string {
  return (starch ?? 'aucun').trim().toLowerCase() || 'aucun'
}

export function starchClass(starch: string | null | undefined): string {
  const k = starchKey(starch)
  return STARCH_CLASS[k] ?? k
}

export interface RecipeFeatures {
  id: string
  recipe: Recipe
  category: Category | null
  family: string
  starch: string
  starchClass: string
  flavor: Flavor
  /** apports d'une portion de la fiche */
  /** apports d'une portion de la fiche (quantités d'origine) */
  nut: Nutrition
  /** apports d'une part moyenne du foyer : quantités ajustées et arrondies du jour type */
  plate: Nutrition
  /** répartition de l'énergie de cette part */
  shares: { protein: number; carbs: number; fat: number }
  /** facteur de portion pour le foyer (1 si les besoins ne sont pas réglés) */
  fit: PortionFit
  /** g de légumes et de fruits par portion de la fiche */
  vegG: number
  fruitG: number
  /** source de protéines principale (espèce : poulet, saumon, lentilles…) */
  mainProtein: string | null
  proteinClass: ProteinClass | null
  /** légumes principaux (≥ 30 g par portion, hors aromates) */
  vegetables: string[]
  /** végétaux différents (légumes, fruits, céréales, légumineuses, oléagineux, herbes) */
  plants: string[]
  /** g de protéines par portion venant du poisson, du poisson gras, des légumineuses */
  fishP: number
  fattyFishP: number
  legumeP: number
  /** g crus par portion : viande rouge et porc (hors charcuterie), charcuterie */
  redMeatG: number
  charcuterieG: number
  /** part des kcal venant de céréales complètes */
  wholeGrainShare: number
  /** préparation + cuisson (min) */
  time: number
  /** 1 de saison, 0 toute l'année, -1 hors saison */
  seasonal: -1 | 0 | 1
  estimatedShare: number
  ingredientIds: string[]
}

export function isFishMeal(f: Pick<RecipeFeatures, 'fishP'>) { return f.fishP >= TARGETS.fishProtein }
export function isFattyFishMeal(f: Pick<RecipeFeatures, 'fattyFishP'>) { return f.fattyFishP >= TARGETS.fattyFishProtein }
export function isLegumeMeal(f: Pick<RecipeFeatures, 'legumeP'>) { return f.legumeP >= TARGETS.legumeProtein }
export function isWholeGrain(f: Pick<RecipeFeatures, 'wholeGrainShare'>) { return f.wholeGrainShare >= TARGETS.wholeGrainShare }

export function recipeFeatures(recipe: Recipe, ingredients: Map<string, Ingredient>, needs: Needs, season: string): RecipeFeatures {
  const per = recipe.servings || 4
  const lines = recipeLines(recipe, ingredients, per)
  let total: Nutrition = ZERO
  let estimatedKcal = 0
  const groupG = new Map<FoodGroup, number>()
  const groupP = new Map<FoodGroup, number>()
  const groupKcal = new Map<FoodGroup, number>()
  const proteinBySpecies = new Map<string, { p: number; group: FoodGroup }>()
  const vegetables = new Map<string, number>()
  const plants = new Set<string>()
  const ids: string[] = []
  for (const l of lines) {
    total = addNutrition(total, l.nutrition)
    if (l.source === 'estimate') estimatedKcal += l.nutrition.kcal
    if (l.ingredientId) ids.push(l.ingredientId)
    const g = l.group
    if (!g || l.grams <= 0) continue
    const grams = l.grams / per
    groupG.set(g, (groupG.get(g) ?? 0) + grams)
    groupP.set(g, (groupP.get(g) ?? 0) + l.nutrition.protein / per)
    groupKcal.set(g, (groupKcal.get(g) ?? 0) + l.nutrition.kcal / per)
    const key = l.ingredientId ?? l.name.toLowerCase()
    if (CLASS_OF[g]) {
      const sp = proteinSpecies(key)
      const cur = proteinBySpecies.get(sp)
      proteinBySpecies.set(sp, { p: (cur?.p ?? 0) + l.nutrition.protein / per, group: cur && cur.p > l.nutrition.protein / per ? cur.group : g })
    }
    if (g === 'legume' && grams >= 30 && !AROMATICS.test(key)) {
      const sp = plantSpecies(key)
      vegetables.set(sp, (vegetables.get(sp) ?? 0) + grams)
    }
    if (PLANT_GROUPS.has(g) && grams >= 3) plants.add(plantSpecies(key))
  }
  const nut = scaleNutrition(total, 1 / per)

  // Source de protéines principale : celle qui apporte le plus de protéines (au moins 5 g par portion)
  let main: { sp: string; p: number; group: FoodGroup } | null = null
  for (const [sp, v] of proteinBySpecies) if (v.p >= 5 && (!main || v.p > main.p)) main = { sp, ...v }

  // Facteur de portion (arrondis du jour type compris) ; sans besoins réglés, écart à un repas de référence
  const reference = needs.average ?? (2000 * needs.share) / 2
  const parts = 2 * (needs.people.length || 2)
  const fit = needs.adjust ? fitRecipe(recipe, ingredients, needs.average, parts, nut.kcal) : { factor: 1, clamped: false, gap: nut.kcal > 0 ? (nut.kcal - reference) / reference : 0 }
  // Apports d'une part moyenne sur les quantités arrondies du jour type : ce que le bilan calculera
  const plate = fit.plate ?? scaleNutrition(recipeNutrition(recipe, ingredients, parts * fit.factor, { rounded: true }), fit.factor)
  const seasons = recipe.seasons ?? []
  const wholeKcal = groupKcal.get('cereale-complete') ?? 0

  return {
    id: recipe.id,
    recipe,
    category: recipe.category,
    family: recipe.family ?? `seul:${recipe.id}`,
    starch: starchKey(recipe.starch),
    starchClass: starchClass(recipe.starch),
    flavor: inferFlavor(recipe, ingredients),
    nut,
    plate,
    shares: energyShares(plate),
    fit,
    vegG: groupG.get('legume') ?? 0,
    fruitG: groupG.get('fruit') ?? 0,
    mainProtein: main?.sp ?? null,
    proteinClass: main ? CLASS_OF[main.group] ?? null : null,
    vegetables: [...vegetables.entries()].sort((a, b) => b[1] - a[1]).map(([k]) => k),
    plants: [...plants],
    fishP: (groupP.get('poisson-maigre') ?? 0) + (groupP.get('poisson-gras') ?? 0) + (groupP.get('fruits-de-mer') ?? 0),
    fattyFishP: groupP.get('poisson-gras') ?? 0,
    legumeP: groupP.get('legumineuse') ?? 0,
    redMeatG: (groupG.get('viande-rouge') ?? 0) + (groupG.get('porc') ?? 0),
    charcuterieG: groupG.get('charcuterie') ?? 0,
    wholeGrainShare: nut.kcal > 0 ? wholeKcal / nut.kcal : 0,
    time: (recipe.prep_min ?? 0) + (recipe.cook_min ?? 0),
    seasonal: seasons.length === 0 || seasons.length >= 4 ? 0 : seasons.includes(season) ? 1 : -1,
    estimatedShare: total.kcal > 0 ? estimatedKcal / total.kcal : 0,
    ingredientIds: ids,
  }
}

const SPECIES_LABEL: Record<string, string> = {
  ble: 'blé', riz: 'riz', 'pomme-de-terre': 'pomme de terre', mais: 'maïs', sarrasin: 'sarrasin', lentilles: 'lentilles',
  'pois-chiche': 'pois chiches', haricot: 'haricots', soja: 'soja', tomate: 'tomate', oignon: 'oignon', epinards: 'épinards',
  boeuf: 'bœuf', oeuf: 'œufs', poulet: 'poulet', porc: 'porc', dinde: 'dinde', canard: 'canard', agneau: 'agneau', veau: 'veau',
  saucisse: 'saucisses', lardons: 'lardons', jambon: 'jambon', saumon: 'saumon', cabillaud: 'cabillaud', thon: 'thon',
  maquereau: 'maquereau', sardines: 'sardines', crevettes: 'crevettes', moules: 'moules', chevre: 'chèvre', feta: 'feta',
}

/** Libellé lisible d'un végétal ou d'une source de protéines (« pomme de terre », « bœuf »…). */
export function speciesLabel(id: string, ingredients?: Map<string, Ingredient>): string {
  if (SPECIES_LABEL[id]) return SPECIES_LABEL[id]
  const ing = ingredients?.get(id)
  if (ing) return ing.name.replace(/\s*\(.*?\)/g, '').toLowerCase()
  return id.replace(/-/g, ' ')
}
