import type { Category, Ingredient, Recipe } from '../types'
import type { Menu, MenuDay, MenuHistory, PantryItem } from '../menu'
import { canMake } from '../meta'
import { isRecipeAllowed } from '../avoid'
import { DEFAULT_FLAVOR } from '../flavors'
import { householdNeeds, householdSize, type Needs, type Person } from '../needs'
import { recipeFeatures, type RecipeFeatures } from './features'
import { AUCUN, WEIGHTS, categoryIndex, costLines, mixTargets, type CostTables, type Model, type SlotInfo, type Weights } from './objective'
import { DEFAULT_MIX, TARGETS, fiberPerDay, type CategoryMix } from './targets'

export interface PlanOptions {
  budgetTarget: number
  budgetCap: number
  coefficient: number
  /** appareils qu'on a (null = pas renseigné : tout est permis) */
  equipment?: string[] | null
  /** aliments évités : ids d'ingrédients ou « groupe:… » (voir avoid.ts) */
  avoided?: string[] | null
  /** personnes du foyer et leurs besoins (kcal/jour) */
  people?: Person[] | null
  /** part de la journée couverte par le déjeuner + le dîner */
  menuShare?: number
  /** ajuster les quantités aux besoins (vrai par défaut quand les besoins sont réglés) */
  adjustPortions?: boolean
  /** recettes par semaine : viande, poisson, végétarien */
  mix?: Partial<CategoryMix> | null
  /** temps max (préparation + cuisson) du lundi au vendredi ; 0 ou null = sans limite */
  weekdayMaxMinutes?: number | null
  /** « Autre » : recettes déjà proposées pour ce jour, à ne pas reproposer */
  proposed?: string[] | null
  /** pour des tests reproductibles */
  random?: () => number
  /** effort de recherche (1 = normal) */
  effort?: number
  /** poids de la fonction objectif (réglages fins, tests) */
  weights?: Partial<Weights>
}

export interface PlanInput {
  base: Menu
  days: MenuDay[]
  recipes: Recipe[]
  ingredients: Map<string, Ingredient>
  pantry: PantryItem[]
  history: MenuHistory
  options: PlanOptions
  season: string
  onlyDay?: number
  /** gâteau retenu pour la semaine (son coût compte dans le budget) */
  cake?: Recipe | null
  cakeServings?: number | null
}

/** Recette qui peut aller dans un menu : un plat (pas un gâteau), visible, qui se garde jusqu'au lendemain midi. */
export function isMenuCandidate(r: Recipe): boolean {
  return r.kind === 'recette' && !r.hidden && !r.archived && (r.lunchbox || r.reheats)
}

export function isEligible(r: Recipe, o: Pick<PlanOptions, 'equipment' | 'avoided'>, ingredients: Map<string, Ingredient>): boolean {
  return isMenuCandidate(r) && canMake(r, o.equipment) && isRecipeAllowed(r, o.avoided, ingredients)
}

const PERISHABLE_AISLES = new Set(['Fruits et légumes', 'Boucherie et volaille', 'Poissonnerie', 'Crèmerie et fromages'])

function daysBetween(a: string, b: string): number {
  const [y1, m1, d1] = a.split('-').map(Number)
  const [y2, m2, d2] = b.split('-').map(Number)
  return Math.round((Date.UTC(y2, m2 - 1, d2) - Date.UTC(y1, m1 - 1, d1)) / 86400000)
}

export interface BuiltModel {
  model: Model
  needs: Needs
  household: number
  /** indice dans feats de chaque recette connue */
  index: Map<string, number>
  /** recettes épinglées à placer (indices), et celles écartées (aliment évité, appareil) */
  pinned: number[]
  pinnedRejected: { recipe: Recipe; reason: string }[]
}

export function buildModel(input: PlanInput): BuiltModel {
  const { recipes, ingredients, pantry, history, options: o, season, days } = input
  const W: Weights = { ...WEIGHTS, ...(o.weights ?? {}) }
  const rand = o.random ?? Math.random
  const needs = householdNeeds(o.people, o.menuShare, o.adjustPortions ?? true)
  const household = householdSize(o.people)
  const byId = new Map(recipes.map((r) => [r.id, r]))

  // Recettes connues : candidates, jours imposés, épinglées, dimanche précédent
  const feats: RecipeFeatures[] = []
  const index = new Map<string, number>()
  const addFeat = (r: Recipe): number => {
    const known = index.get(r.id)
    if (known !== undefined) return known
    index.set(r.id, feats.length)
    feats.push(recipeFeatures(r, ingredients, needs, season))
    return feats.length - 1
  }
  const candidates: number[] = []
  const pinned: number[] = []
  const pinnedRejected: BuiltModel['pinnedRejected'] = []
  const available: Record<Category, number> = { viande: 0, poisson: 0, vegetarien: 0 }
  for (const r of recipes) {
    if (r.pinned && isMenuCandidate(r)) {
      if (!canMake(r, o.equipment)) { pinnedRejected.push({ recipe: r, reason: 'il manque un appareil' }); continue }
      if (!isRecipeAllowed(r, o.avoided, ingredients)) { pinnedRejected.push({ recipe: r, reason: 'il contient un aliment évité' }); continue }
    }
    if (!isEligible(r, o, ingredients)) continue
    const k = addFeat(r)
    candidates.push(k)
    if (r.category) available[r.category]++
    if (r.pinned) pinned.push(k)
  }
  for (const d of days) {
    const r = d.recipe_id ? byId.get(d.recipe_id) : undefined
    if (r) addFeat(r)
  }
  const prevDay = history.previousSunday
  const prevRecipe = prevDay?.include_leftovers && !prevDay.skipped && prevDay.recipe_id ? byId.get(prevDay.recipe_id) : undefined
  const prev = prevRecipe ? addFeat(prevRecipe) : -1

  // Jours
  const slots: SlotInfo[] = days.map((d, i) => {
    const base = household * (d.include_leftovers ? 2 : 1)
    return { date: d.day, budgetServings: Math.min(d.servings, base), meals: d.include_leftovers ? 1 + 1 : 1, weekday: i < 5, leftovers: d.include_leftovers }
  })

  // Identifiants entiers des caractéristiques (comparaisons rapides)
  const ids = new Map<string, number>()
  const idOf = (k: string) => { let v = ids.get(k); if (v === undefined) { v = ids.size; ids.set(k, v) } return v }
  const plantIds = new Map<string, number>()
  const vegIds = new Map<string, number>()
  const nF = feats.length
  const m: Model = {
    feats, candidates, slots, prev, needs, W,
    mixTarget: mixTargets({ ...DEFAULT_MIX, ...(o.mix ?? {}) } as CategoryMix, available),
    budgetTarget: o.budgetTarget, budgetCap: o.budgetCap,
    weekdayMax: o.weekdayMaxMinutes && o.weekdayMaxMinutes > 0 ? o.weekdayMaxMinutes : 0,
    fiberPerMeal: (fiberPerDay(needs) * needs.share) / 2,
    allowFish: available.poisson > 0,
    allowFattyFish: false,
    allowLegumes: false,
    cat: new Int8Array(nF), fam: new Int32Array(nF), starch: new Int32Array(nF), starchCls: new Int32Array(nF),
    flavor: new Int32Array(nF), flavorIsDefault: new Uint8Array(nF), protSp: new Int32Array(nF), protCls: new Int32Array(nF),
    veg: [], plants: [], nPlants: 0, nVeg: 0,
    kcal: new Float64Array(nF), prot: new Float64Array(nF), carb: new Float64Array(nF), fat: new Float64Array(nF),
    fib: new Float64Array(nF), vegG: new Float64Array(nF), redMeat: new Float64Array(nF), charc: new Float64Array(nF),
    fish: new Uint8Array(nF), fatty: new Uint8Array(nF), legume: new Uint8Array(nF), whole: new Uint8Array(nF),
    lunchbox: new Uint8Array(nF), time: new Float64Array(nF), factor: new Float64Array(nF), staticCost: new Float64Array(nF),
    cost: null as unknown as CostTables, costIdx: [], costAmt: [], staplesPerPortion: new Float64Array(nF),
  }

  // Semaines depuis le dernier passage de chaque recette
  const weeksAgo = new Map<string, number>(history.weeksAgo ?? [])
  if (!history.weeksAgo) for (const id of history.recentRecipeIds) weeksAgo.set(id, 2)
  const draft = new Set<string>()
  if (input.onlyDay === undefined) for (const d of days) if (!d.locked && d.recipe_id) draft.add(d.recipe_id)

  // Coût : un indice par ingrédient utilisé
  const ingIndex = new Map<string, number>()
  const ingIdx = (id: string) => { let v = ingIndex.get(id); if (v === undefined) { v = ingIndex.size; ingIndex.set(id, v) } return v }
  const lineCache: { needs: Map<string, number>; staples: number }[] = []
  const typicalParts = 2 * household
  for (const f of feats) {
    const cl = costLines(f.recipe, ingredients, typicalParts * f.fit.factor)
    lineCache.push(cl)
    for (const id of cl.needs.keys()) ingIdx(id)
  }
  const cake = input.cake ?? null
  const cakeLines = cake ? costLines(cake, ingredients, input.cakeServings ?? cake.servings) : null
  if (cakeLines) for (const id of cakeLines.needs.keys()) ingIdx(id)
  for (const p of pantry) if (p.ingredient_id && ingredients.has(p.ingredient_id) && !ingredients.get(p.ingredient_id)!.is_staple) ingIdx(p.ingredient_id)

  const nI = ingIndex.size
  const cost: CostTables = {
    n: nI, ids: [...ingIndex.keys()], price: new Float64Array(nI), pack: new Float64Array(nI), wholePiece: new Uint8Array(nI),
    perishable: new Uint8Array(nI), stock: new Float64Array(nI), present: new Uint8Array(nI), expiry: new Int32Array(nI).fill(99), fixedNeed: new Float64Array(nI),
    fixedIdx: new Int32Array(0), fixedStaples: 0,
  }
  for (const [id, k] of ingIndex) {
    const ing = ingredients.get(id)!
    const p = ing.price ?? 0
    cost.price[k] = (ing.unit === 'piece' ? p : p / 1000) * o.coefficient
    cost.pack[k] = ing.pack_size && ing.pack_size > 0 ? ing.pack_size : 0
    cost.wholePiece[k] = !cost.pack[k] && ing.unit === 'piece' && !ing.piece_weight ? 1 : 0
    cost.perishable[k] = PERISHABLE_AISLES.has(ing.aisle) ? 1 : 0
  }
  const weekStart = days[0]?.day ?? input.base.week_start
  for (const p of pantry) {
    if (!p.ingredient_id) continue
    const k = ingIndex.get(p.ingredient_id)
    if (k === undefined) continue
    if (p.quantity !== null && p.quantity > 0) cost.stock[k] += p.quantity
    else if (p.quantity === null) cost.present[k] = 1
    if (p.expires_on) {
      const d = daysBetween(weekStart, p.expires_on)
      if (d < 7) cost.expiry[k] = Math.min(cost.expiry[k], Math.max(0, d))
    }
  }
  if (cake && cakeLines) {
    const servings = input.cakeServings ?? cake.servings
    for (const [id, a] of cakeLines.needs) cost.fixedNeed[ingIndex.get(id)!] += a * servings
    cost.fixedIdx = Int32Array.from([...cakeLines.needs.keys()].map((id) => ingIndex.get(id)!))
    cost.fixedStaples = cakeLines.staples * servings * o.coefficient
  }
  m.cost = cost

  // Tableaux par recette
  let fattyAvailable = false
  let legumesAvailable = false
  feats.forEach((f, k) => {
    m.cat[k] = categoryIndex(f.category)
    m.fam[k] = idOf(`famille:${f.family}`)
    m.starch[k] = idOf(`féculent:${f.starch}`)
    m.starchCls[k] = f.starchClass === 'aucun' ? AUCUN : idOf(`classe:${f.starchClass}`)
    m.flavor[k] = idOf(`saveur:${f.flavor}`)
    m.flavorIsDefault[k] = f.flavor === DEFAULT_FLAVOR ? 1 : 0
    m.protSp[k] = f.mainProtein ? idOf(`protéine:${f.mainProtein}`) : -1
    m.protCls[k] = f.proteinClass ? idOf(`classe-protéine:${f.proteinClass}`) : -1
    m.veg.push(Int32Array.from(f.vegetables, (v) => { let x = vegIds.get(v); if (x === undefined) { x = vegIds.size; vegIds.set(v, x) } return x }))
    m.plants.push(Int32Array.from(f.plants, (v) => { let x = plantIds.get(v); if (x === undefined) { x = plantIds.size; plantIds.set(v, x) } return x }))
    const fac = f.fit.factor
    m.factor[k] = fac
    // apports d'une part, sur les quantités arrondies du jour type (comme le bilan)
    m.kcal[k] = f.plate.kcal
    m.prot[k] = f.plate.protein
    m.carb[k] = f.plate.carbs
    m.fat[k] = f.plate.fat
    m.fib[k] = f.plate.fiber
    m.vegG[k] = f.vegG * fac
    m.redMeat[k] = f.redMeatG * fac
    m.charc[k] = f.charcuterieG * fac
    m.fish[k] = f.fishP >= TARGETS.fishProtein ? 1 : 0
    m.fatty[k] = f.fattyFishP >= TARGETS.fattyFishProtein ? 1 : 0
    m.legume[k] = f.legumeP >= TARGETS.legumeProtein ? 1 : 0
    m.whole[k] = f.wholeGrainShare >= TARGETS.wholeGrainShare ? 1 : 0
    m.lunchbox[k] = f.recipe.lunchbox ? 1 : 0
    m.time[k] = f.time
    const cl = lineCache[k]
    m.costIdx.push(Int32Array.from(cl.needs.keys(), (id) => ingIndex.get(id)!))
    m.costAmt.push(Float64Array.from(cl.needs.values()))
    m.staplesPerPortion[k] = cl.staples * o.coefficient
    if (candidates.includes(k)) {
      if (m.fatty[k]) fattyAvailable = true
      if (m.legume[k]) legumesAvailable = true
    }
    m.staticCost[k] = staticCost(f, m, W, weeksAgo.get(f.id), draft.has(f.id), rand)
  })
  m.allowFattyFish = fattyAvailable
  m.allowLegumes = legumesAvailable
  m.nPlants = plantIds.size
  m.nVeg = vegIds.size
  return { model: m, needs, household, index, pinned, pinnedRejected }
}

/** Pénalités propres à une recette (préférences, saison, récence, portion, équilibre du plat). */
function staticCost(f: RecipeFeatures, m: Model, W: Weights, weeksAgo: number | undefined, inDraft: boolean, rand: () => number): number {
  const r = f.recipe
  let s = rand() * W.noise
  if (r.liked) s -= W.liked
  if (r.disliked) s += W.disliked
  if (f.seasonal === 1) s -= W.seasonIn
  else if (f.seasonal === -1) s += W.seasonOut
  if (weeksAgo !== undefined && weeksAgo >= 1) s += (W.recency[Math.min(weeksAgo, W.recency.length - 1)] ?? 0) * (r.liked ? 0.6 : 1)
  else if (!r.liked) s -= W.novelty
  if (inDraft) s += W.draft
  // Portion : l'écart restant au repas visé, et un facteur loin de 1 (portion inhabituelle)
  const tol = m.needs.adjust ? 0.015 : 0.15
  s += W.kcalGap * 100 * Math.max(0, Math.abs(f.fit.gap) - tol)
  const lf = Math.log(f.fit.factor)
  s += W.factorDev * lf * lf
  // Plat très déséquilibré à lui seul
  const sh = f.shares
  if (sh.fat > 48) s += W.macroRecipe * (sh.fat - 48)
  if (sh.protein < 12) s += W.macroRecipe * 2 * (12 - sh.protein)
  if (sh.carbs < 25) s += W.macroRecipe * (25 - sh.carbs)
  const protein = f.plate.protein
  if (protein < TARGETS.proteinPerMeal) s += W.proteinShort * (TARGETS.proteinPerMeal - protein)
  if (f.estimatedShare > 0.3) s += W.estimated * f.estimatedShare
  return s
}
