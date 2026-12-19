import type { Category, Ingredient, Recipe } from '../types'
import type { Needs } from '../needs'
import { effectiveUnit, pieceGramsOf, scaleQuantity, toBaseAmount } from '../quantities'
import type { RecipeFeatures } from './features'
import { TARGETS, type CategoryMix } from './targets'

// ---------------------------------------------------------------------------
// Fonction objectif : la « note » d'une semaine (plus elle est basse, mieux c'est)
// ---------------------------------------------------------------------------
// Elle additionne des pénalités pondérées : nutrition (kcal, macronutriments, fibres,
// légumes, repères du PNNS), diversité (aliments, féculents, saveurs, familles de plats),
// préférences (likes, saison, frigo, temps en semaine), budget et gaspillage.
// Les poids forment des paliers, du plus fort au plus faible :
// 1. règles « dures » : même plat deux fois, plafond du budget ;
// 2. repères du bilan (macros, fibres, légumes, poisson, légumes secs, viande, variété) : un repère
//    manqué pèse autant que 14 € au-dessus de l'objectif : l'équilibre passe avant le budget ;
// 3. objectif de budget (dès le premier euro au-dessus) et plats des dernières semaines ;
// 4. confort : variété au-delà des repères, cuisines, féculents, saison, préférences.
// Un menu ne dépasse donc l'objectif que pour tenir l'équilibre ou ne pas resservir un plat récent.

export const WEIGHTS = {
  duplicate: 5000,
  familyConsecutive: 150,
  familyRepeat: 25,
  categoryMix: 35,
  categoryConsecutive: 4,
  proteinSame: 30,
  proteinClassExcess: 15,
  proteinClassConsecutive: 12,
  starchRepeat: 8,
  starchConsecutive: 12,
  flavorExcess: 12,
  flavorConsecutive: 10,
  flavorVariety: 4, // bonus par cuisine différente dans la semaine
  vegRepeat: 4,
  plantVariety: 4,
  plantCap: 40,
  kcalGap: 4, // par % d'écart au repas visé (au-delà de 1,5 %)
  factorDev: 25, // × (ln facteur)²
  macroWeek: 6, // par point de % hors fourchette
  macroWeekSq: 1,
  macroRecipe: 0.5,
  fiberShort: 8, // par g manquant par repas
  vegShort: 0.25, // par g manquant par repas
  vegBonus: 0.1, // par g au-delà de la cible (jusqu'à +100 g)
  proteinShort: 0.8, // par g manquant par repas
  fishMissing: 25, // par repas de poisson manquant
  fattyFishMissing: 20,
  legumeMissing: 18,
  redMeatOver: 0.3, // par g au-delà de 500 g cuits
  charcuterieOver: 2, // par g au-delà de 150 g
  repereMissed: 300, // par repère du bilan manqué (macros, fibres, légumes, poisson, légumes secs, viande, variété) : le bilan le signale
  wholeGrain: 3, // bonus par plat à féculent complet (3 au plus)
  recency: [0, 280, 200, 140, 100, 30, 12, 5, 2], // selon le nombre de semaines depuis le dernier passage
  novelty: 1,
  liked: 6,
  disliked: 250, // « Je n'aime pas » : presque jamais, même pour tenir le budget
  seasonIn: 3,
  seasonOut: 25,
  weekdayOver: 200, // plat qui dépasse le temps réglé, du lundi au vendredi
  weekdayTime: 5, // par minute au-delà de la limite
  longWeekday: 6, // plat de plus de 90 min en semaine (sans limite réglée)
  lunchbox: 60, // plat qui ne se garde pas jusqu'au lendemain midi
  pantry: 4, // bonus par € de frigo ou de placard utilisé
  pantryItem: 4, // bonus par produit du frigo ou du placard utilisé
  pantryPresent: 3, // produit du frigo sans quantité notée, utilisé
  pantryUrgent: 10, // produit qui périme cette semaine, utilisé à temps
  pantryLate: 30, // utilisé après sa date
  draft: 40, // « Régénérer » : plat du brouillon précédent (on veut d'autres plats, même avec un budget serré)
  noise: 10, // part de hasard (pour que deux menus ne se ressemblent pas)
  costLinear: 0.3, // par €
  costOverTarget: 20, // par € au-delà de l'objectif
  targetOver: 60, // dès que l'objectif est dépassé (la barre du budget passe à l'orange)
  capBase: 2000, // dépassement du plafond
  capPerEuro: 100,
  waste: 0.5, // par € de produits frais entamés et non utilisés
  estimated: 4, // recette dont les apports sont surtout estimés
}

export type Weights = typeof WEIGHTS

const CATS: Category[] = ['viande', 'poisson', 'vegetarien']

export interface SlotInfo {
  date: string
  /** portions comptées dans le budget (hors invités et surplus) */
  budgetServings: number
  /** repas par personne : dîner + déjeuner du lendemain */
  meals: number
  weekday: boolean
  leftovers: boolean
}

export interface CostTables {
  n: number
  ids: string[]
  /** € par unité de base, coefficient du magasin compris */
  price: Float64Array
  pack: Float64Array
  /** pièce achetée à l'unité (pas de paquet, pas de poids) */
  wholePiece: Uint8Array
  perishable: Uint8Array
  stock: Float64Array
  /** produit présent dans le frigo ou le placard, sans quantité notée */
  present: Uint8Array
  /** premier jour (0 = lundi) où le produit du frigo n'est plus bon ; 99 = pas de date proche */
  expiry: Int32Array
  /** besoins fixes de la semaine (gâteau), unité de base */
  fixedNeed: Float64Array
  /** indices des ingrédients qui ont un besoin fixe */
  fixedIdx: Int32Array
  fixedStaples: number
}

export interface Model {
  feats: RecipeFeatures[]
  /** recettes éligibles pour un jour libre (indices dans feats) */
  candidates: number[]
  slots: SlotInfo[]
  prev: number
  needs: Needs
  mixTarget: Float64Array
  W: Weights
  budgetTarget: number
  budgetCap: number
  weekdayMax: number
  fiberPerMeal: number
  allowFish: boolean
  allowFattyFish: boolean
  allowLegumes: boolean
  // caractéristiques par recette (tableaux pour aller vite)
  cat: Int8Array
  fam: Int32Array
  starch: Int32Array
  starchCls: Int32Array
  flavor: Int32Array
  flavorIsDefault: Uint8Array
  protSp: Int32Array
  protCls: Int32Array
  veg: Int32Array[]
  plants: Int32Array[]
  nPlants: number
  nVeg: number
  /** par repas moyen (portion × facteur) */
  kcal: Float64Array
  prot: Float64Array
  carb: Float64Array
  fat: Float64Array
  fib: Float64Array
  vegG: Float64Array
  redMeat: Float64Array
  charc: Float64Array
  fish: Uint8Array
  fatty: Uint8Array
  legume: Uint8Array
  whole: Uint8Array
  lunchbox: Uint8Array
  time: Float64Array
  factor: Float64Array
  /** pénalités qui ne dépendent que de la recette */
  staticCost: Float64Array
  // coût
  cost: CostTables
  costIdx: Int32Array[]
  /** besoin par portion de la fiche, unité de base de l'ingrédient */
  costAmt: Float64Array[]
  staplesPerPortion: Float64Array
}

export function categoryIndex(c: Category | null): number {
  return c ? CATS.indexOf(c) : -1
}

export function mixTargets(mix: CategoryMix, available: Record<Category, number>): Float64Array {
  const t = new Float64Array(3)
  let total = 0
  for (const c of CATS) total += Math.max(0, mix[c] ?? 0)
  if (total <= 0) total = 1
  // Catégorie sans aucune recette possible (aliments évités…) : sa part va aux autres.
  let lost = 0
  CATS.forEach((c, i) => {
    t[i] = (Math.max(0, mix[c] ?? 0) * 7) / total
    if (!available[c]) { lost += t[i]; t[i] = 0 }
  })
  const rest = CATS.reduce((s, c, i) => s + (available[c] ? t[i] : 0), 0)
  if (lost > 0) {
    CATS.forEach((c, i) => {
      if (!available[c]) return
      t[i] += rest > 0 ? (lost * t[i]) / rest : lost / CATS.filter((x) => available[x]).length
    })
  }
  return t
}

/**
 * Besoin en unité de base de chaque ingrédient non « de base », par portion de la fiche, quand on
 * cuisine `servings` portions (quantités arrondies comme sur la fiche : une boîte entamée, un œuf
 * de plus… comptent). Le cake et les jours types sont ainsi estimés comme le calcul exact.
 */
export function costLines(r: Recipe, ingredients: Map<string, Ingredient>, servings = r.servings || 4): { needs: Map<string, number>; staples: number } {
  const per = r.servings || 4
  const S = servings > 0 ? servings : per
  const ratio = S / per
  const needs = new Map<string, number>()
  let staples = 0
  for (const ri of r.ingredients) {
    const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
    if (!ing) continue
    const unit = effectiveUnit(ri, ing)
    const base = toBaseAmount(scaleQuantity(ri.quantity, unit, ratio, ing.is_seasoning, pieceGramsOf(ing)), unit, ing) / S
    if (ing.is_staple) {
      if (ing.price !== null && ing.price !== undefined) staples += ing.unit === 'piece' ? base * ing.price : (base / 1000) * ing.price
      continue
    }
    needs.set(ing.id, (needs.get(ing.id) ?? 0) + base)
  }
  return { needs, staples }
}

// Tableaux de travail réutilisés d'une évaluation à l'autre (pas d'allocation dans la boucle).
let needBuf = new Float64Array(0)
let touched = new Int32Array(0)
let plantStamp = new Int32Array(0)
let vegCount = new Int32Array(0)
let firstUse = new Int32Array(0)
let stamp = 0

export interface Breakdown {
  [term: string]: number
}

/**
 * Marge de sécurité des repères : le bilan est calculé sur les quantités arrondies et le jour réel,
 * l'optimiseur sur les portions types. On vise donc un peu à l'intérieur des seuils du bilan.
 */
const MARGIN = 0.02
const MARGIN_PCT = 0.3

/**
 * Coût d'une semaine (`week[i]` = indice de recette du jour i, -1 = vide).
 * `out` reçoit le détail par terme si on le demande (pour les tests et le réglage des poids).
 */
export function evaluate(m: Model, week: Int32Array | number[], out?: Breakdown): number {
  const W = m.W
  const n = week.length
  let J = 0
  const add = out ? (k: string, v: number) => { out[k] = (out[k] ?? 0) + v; J += v } : (_k: string, v: number) => { J += v }

  // --- Par jour ----------------------------------------------------------
  let P = 0, C = 0, F = 0, FIB = 0, VEG = 0, MEALS = 0
  let fishMeals = 0, fattyMeals = 0, legumeMeals = 0, red = 0, charc = 0, whole = 0
  const catCount = [0, 0, 0]
  for (let i = 0; i < n; i++) {
    const f = week[i]
    if (f < 0) continue
    const s = m.slots[i]
    add('preferences', m.staticCost[f])
    if (s.weekday) {
      if (m.weekdayMax > 0) { if (m.time[f] > m.weekdayMax) add('temps', W.weekdayOver + W.weekdayTime * (m.time[f] - m.weekdayMax)) }
      else if (m.time[f] > 90) add('temps', W.longWeekday)
    }
    if (s.leftovers && !m.lunchbox[f]) add('boite', W.lunchbox)
    const meals = s.meals
    MEALS += meals
    P += meals * m.prot[f]; C += meals * m.carb[f]; F += meals * m.fat[f]
    FIB += meals * m.fib[f]; VEG += meals * m.vegG[f]
    if (m.fish[f]) fishMeals += meals
    if (m.fatty[f]) fattyMeals += meals
    if (m.legume[f]) legumeMeals += meals
    red += meals * m.redMeat[f]
    charc += meals * m.charc[f]
    if (m.whole[f]) whole++
    const c = m.cat[f]
    if (c >= 0) catCount[c]++
  }

  // --- Répétitions dans la semaine --------------------------------------------
  let protDishes = 0, protRepeats = 0
  for (let i = 0; i < n; i++) {
    const a = week[i]
    if (a < 0) continue
    let sameRecipe = 0, sameFam = 0, sameProt = 0, sameCls = 0, sameStarch = 0, sameFlavor = 0
    for (let j = 0; j < i; j++) {
      const b = week[j]
      if (b < 0) continue
      if (a === b) sameRecipe++
      if (m.fam[a] === m.fam[b]) sameFam++
      if (m.protSp[a] >= 0 && m.protSp[a] === m.protSp[b]) sameProt++
      if (m.protCls[a] >= 0 && m.protCls[a] === m.protCls[b]) sameCls++
      if (m.starch[a] === m.starch[b] && m.starchCls[a] !== AUCUN) sameStarch++
      if (m.flavor[a] === m.flavor[b]) sameFlavor++
    }
    // Le k-ième doublon coûte de plus en plus cher : 1, 3, 5… (somme = (k)²)
    if (sameRecipe) add('doublons', W.duplicate * sameRecipe)
    if (sameFam) add('familles', W.familyRepeat * sameFam)
    if (sameProt) add('proteines', W.proteinSame * (2 * sameProt - 1))
    if (m.protSp[a] >= 0) { protDishes++; if (sameProt) protRepeats++ }
    if (sameCls >= 2) add('proteines', W.proteinClassExcess * (2 * (sameCls - 1) - 1))
    if (sameStarch) add('feculents', W.starchRepeat * (2 * sameStarch - 1))
    const limit = m.flavorIsDefault[a] ? 3 : 2
    if (sameFlavor >= limit) add('saveurs', W.flavorExcess * (2 * (sameFlavor - limit + 1) - 1))
  }

  // --- Plats qui se suivent (dîner, puis déjeuner du lendemain, puis dîner suivant) ---
  for (let i = 0; i < n; i++) {
    const b = week[i]
    const a = i === 0 ? m.prev : week[i - 1]
    if (a < 0 || b < 0) continue
    const w = i === 0 ? 0.5 : 1 // le lundi suit le dimanche d'avant : un peu moins grave
    if (m.fam[a] === m.fam[b]) add('enchainements', w * W.familyConsecutive)
    if (m.protCls[a] >= 0 && m.protCls[a] === m.protCls[b]) add('enchainements', w * W.proteinClassConsecutive)
    if (m.starchCls[a] === m.starchCls[b] && m.starchCls[a] !== AUCUN) add('enchainements', w * W.starchConsecutive)
    if (m.flavor[a] === m.flavor[b]) add('enchainements', w * W.flavorConsecutive * (m.flavorIsDefault[a] ? 0.3 : 1))
    if (m.cat[a] >= 0 && m.cat[a] === m.cat[b]) add('enchainements', w * W.categoryConsecutive)
  }

  // --- Cuisines différentes -------------------------------------------------------------
  let flavors = 0
  for (let i = 0; i < n; i++) {
    const a = week[i]
    if (a < 0) continue
    let seen = false
    for (let j = 0; j < i; j++) if (week[j] >= 0 && m.flavor[week[j]] === m.flavor[a]) { seen = true; break }
    if (!seen) flavors++
  }
  add('saveurs', -W.flavorVariety * flavors)

  // --- Équilibre viande / poisson / végétarien ----------------------------------
  let mixDev = 0
  for (let c = 0; c < 3; c++) mixDev += Math.abs(catCount[c] - m.mixTarget[c])
  add('categories', W.categoryMix * mixDev)

  // --- Légumes et végétaux différents -----------------------------------------
  stamp++
  if (plantStamp.length < m.nPlants) plantStamp = new Int32Array(m.nPlants)
  if (vegCount.length < m.nVeg) vegCount = new Int32Array(m.nVeg)
  let distinct = 0
  for (let i = 0; i < n; i++) {
    const f = week[i]
    if (f < 0) continue
    const ps = m.plants[f]
    for (let k = 0; k < ps.length; k++) if (plantStamp[ps[k]] !== stamp) { plantStamp[ps[k]] = stamp; distinct++ }
  }
  add('vegetaux', -W.plantVariety * Math.min(distinct, W.plantCap))
  // Repère « Variété » du bilan : assez de végétaux différents et de sources de protéines différentes
  if (distinct < TARGETS.plantsPerWeek || protDishes - protRepeats < Math.min(6, protDishes)) add('vegetaux', W.repereMissed)
  for (let i = 0; i < n; i++) {
    const f = week[i]
    if (f < 0) continue
    const vs = m.veg[f]
    for (let k = 0; k < vs.length; k++) {
      const c = ++vegCount[vs[k]]
      if (c > 2) add('legumes-repetes', W.vegRepeat)
    }
  }
  for (let i = 0; i < n; i++) { const f = week[i]; if (f >= 0) for (const v of m.veg[f]) vegCount[v] = 0 }

  // --- Nutrition de la semaine --------------------------------------------------
  if (MEALS > 0) {
    const e = P * 4 + C * 4 + F * 9
    if (e > 0) {
      const shares = [(P * 400) / e, (C * 400) / e, (F * 900) / e]
      const ranges = [TARGETS.macros.protein, TARGETS.macros.carbs, TARGETS.macros.fat]
      let out = false
      for (let k = 0; k < 3; k++) {
        const d = shares[k] < ranges[k][0] ? ranges[k][0] - shares[k] : shares[k] > ranges[k][1] ? shares[k] - ranges[k][1] : 0
        if (d > 0) add('macronutriments', W.macroWeek * d + W.macroWeekSq * d * d)
        if (shares[k] < ranges[k][0] + MARGIN_PCT || shares[k] > ranges[k][1] - MARGIN_PCT) out = true
      }
      if (out) add('macronutriments', W.repereMissed)
    }
    const fiber = FIB / MEALS
    if (fiber < m.fiberPerMeal) add('fibres', W.fiberShort * (m.fiberPerMeal - fiber))
    if (fiber < m.fiberPerMeal * (TARGETS.fiberTolerance + MARGIN)) add('fibres', W.repereMissed)
    const veg = VEG / MEALS
    if (veg < TARGETS.vegPerMeal) add('legumes', W.vegShort * (TARGETS.vegPerMeal - veg))
    if (veg < TARGETS.vegPerMeal * (TARGETS.vegTolerance + MARGIN)) add('legumes', W.repereMissed)
    else add('legumes', -W.vegBonus * Math.min(100, veg - TARGETS.vegPerMeal))
    // Repères du PNNS, pour une personne sur la semaine
    if (m.allowFish && fishMeals < TARGETS.fishMeals) add('pnns', W.fishMissing * (TARGETS.fishMeals - fishMeals))
    if (m.allowFattyFish && fattyMeals < TARGETS.fattyFishMeals) add('pnns', W.fattyFishMissing * (TARGETS.fattyFishMeals - fattyMeals))
    if (m.allowLegumes && legumeMeals < TARGETS.legumeMeals) add('pnns', W.legumeMissing * (TARGETS.legumeMeals - legumeMeals))
    if ((m.allowFish && fishMeals < TARGETS.fishMeals) || (m.allowFattyFish && fattyMeals < TARGETS.fattyFishMeals)) add('pnns', W.repereMissed)
    if (m.allowLegumes && legumeMeals < TARGETS.legumeMeals) add('pnns', W.repereMissed)
    const redCooked = red * TARGETS.meatCookingYield
    if (redCooked > TARGETS.redMeatCooked) add('pnns', W.redMeatOver * (redCooked - TARGETS.redMeatCooked))
    if (charc > TARGETS.charcuterie) add('pnns', W.charcuterieOver * (charc - TARGETS.charcuterie))
    if (redCooked > TARGETS.redMeatCooked * (1 - MARGIN) || charc > TARGETS.charcuterie * (1 - MARGIN)) add('pnns', W.repereMissed)
    add('pnns', -W.wholeGrain * Math.min(3, whole))
  }

  // --- Budget, frigo et gaspillage ---------------------------------------------------
  const c = weekCost(m, week)
  const over = c.cost - m.budgetTarget
  add('budget', W.costLinear * c.cost + (over > 0 ? W.targetOver + W.costOverTarget * over : 0))
  if (c.cost > m.budgetCap) add('plafond', W.capBase + W.capPerEuro * (c.cost - m.budgetCap))
  add('gaspillage', W.waste * c.waste)
  add('frigo', -W.pantry * c.pantryValue + c.urgency)
  return J
}

/** Valeur interne des recettes sans féculent (« aucun ») : jamais comptées comme répétées. */
export const AUCUN = -2

export interface WeekCostEstimate {
  /** € : paquets entiers, frigo déduit, produits de base au prorata, gâteau compris */
  cost: number
  /** € de produits du frigo utilisés */
  pantryValue: number
  /** € de produits frais entamés qui resteront */
  waste: number
  /** bonus (négatif) ou pénalité pour les produits du frigo qui périment cette semaine */
  urgency: number
}

/** Coût d'une semaine tel que l'algorithme l'estime (quantités proportionnelles, sans arrondi). */
export function weekCost(m: Model, week: Int32Array | number[]): WeekCostEstimate {
  const t = m.cost
  const W = m.W
  if (needBuf.length < t.n) { needBuf = new Float64Array(t.n); touched = new Int32Array(t.n); firstUse = new Int32Array(t.n).fill(99) }
  let nt = 0
  let staples = t.fixedStaples
  for (let q = 0; q < t.fixedIdx.length; q++) {
    const k = t.fixedIdx[q]
    if (needBuf[k] === 0) touched[nt++] = k
    needBuf[k] += t.fixedNeed[k]
  }
  for (let i = 0; i < week.length; i++) {
    const f = week[i]
    if (f < 0) continue
    const portions = m.slots[i].budgetServings * m.factor[f]
    const idx = m.costIdx[f]
    const amt = m.costAmt[f]
    for (let k = 0; k < idx.length; k++) {
      const g = idx[k]
      if (needBuf[g] === 0) touched[nt++] = g
      needBuf[g] += amt[k] * portions
      if (i < firstUse[g]) firstUse[g] = i
    }
    staples += m.staplesPerPortion[f] * portions
  }
  let cost = staples
  let pantryValue = 0
  let waste = 0
  let urgency = 0
  for (let q = 0; q < nt; q++) {
    const g = touched[q]
    const need = needBuf[g]
    needBuf[g] = 0
    const first = firstUse[g]
    firstUse[g] = 99
    const fromStock = Math.min(need, t.stock[g])
    const toBuy = need - fromStock
    pantryValue += fromStock * t.price[g]
    if (fromStock > 0) urgency -= W.pantryItem
    if (t.present[g]) urgency -= W.pantryPresent
    if (t.expiry[g] < 99 && first < 99) urgency += first <= t.expiry[g] ? -W.pantryUrgent : W.pantryLate
    if (toBuy <= 1e-9) continue
    let bought = toBuy
    if (t.pack[g] > 0) bought = Math.ceil(toBuy / t.pack[g] - 1e-9) * t.pack[g]
    else if (t.wholePiece[g]) bought = Math.ceil(toBuy - 1e-9)
    cost += bought * t.price[g]
    if (t.perishable[g]) waste += (bought - toBuy) * t.price[g]
  }
  return { cost, pantryValue, waste, urgency }
}

