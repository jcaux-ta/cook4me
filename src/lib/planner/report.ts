import type { Ingredient, Recipe } from '../types'
import type { Menu, MenuDay } from '../menu'
import { asServed, baseServings } from '../menu'
import { energyShares, recipeNutrition, type Nutrition } from '../nutrition'
import { personShares, type Needs } from '../needs'
import { NO_SCALE, type PortionScale } from '../portions'
import type { Flavor } from '../flavors'
import { recipeFeatures, isFattyFishMeal, isFishMeal, isLegumeMeal, isWholeGrain, type ProteinClass, type RecipeFeatures } from './features'
import { TARGETS, fiberPerDay } from './targets'

// ---------------------------------------------------------------------------
// Bilan d'un menu : kcal par personne et par jour, équilibre de la semaine, diversité
// ---------------------------------------------------------------------------
// Les apports sont calculés sur les quantités réellement cuisinées (celles qu'affiche la fiche
// pour le jour : portions ajustées, invités compris, arrondis pratiques).

export type CheckStatus = 'ok' | 'warn' | 'info'

export interface Check {
  id: string
  label: string
  status: CheckStatus
  detail: string
}

export interface MealInfo {
  recipe: Recipe
  /** kcal de l'assiette de chaque personne */
  kcal: number[]
}

export interface DayInfo {
  date: string
  lunch: MealInfo | null
  dinner: MealInfo | null
  /** kcal du déjeuner + du dîner, par personne (null si un des deux repas manque) */
  total: (number | null)[]
}

export interface PersonInfo {
  name: string
  /** kcal visées pour le déjeuner + le dîner */
  target: number
  /** moyenne des jours complets */
  average: number | null
  /** écart relatif de la moyenne à l'objectif */
  deviation: number | null
  /** plus grand écart d'un jour complet */
  worstDay: number | null
}

export interface WeekNutrition extends Nutrition {
  /** repas par personne comptés (dîners + déjeuners du lendemain) */
  meals: number
  shares: { protein: number; carbs: number; fat: number }
  kcalPerMeal: number
  proteinPerMeal: number
  fiberPerMeal: number
  vegPerMeal: number
}

export interface PnnsInfo {
  fishMeals: number
  fattyFishMeals: number
  legumeMeals: number
  /** g de viande hors volaille, cuite, par personne */
  redMeatCooked: number
  charcuterie: number
  wholeGrainDishes: number
}

export interface DiversityInfo {
  plants: string[]
  proteins: string[]
  proteinClasses: ProteinClass[]
  starches: string[]
  flavors: Flavor[]
  families: string[]
}

export interface MenuReport {
  /** les besoins sont réglés : kcal par personne */
  configured: boolean
  people: PersonInfo[]
  days: DayInfo[]
  week: WeekNutrition
  pnns: PnnsInfo
  diversity: DiversityInfo
  checks: Check[]
  /** ingrédients dont les valeurs sont estimées */
  estimated: string[]
}

const fmt = (n: number) => Math.round(n).toLocaleString('fr-FR')
const pct = (n: number) => `${Math.round(n)} %`

/**
 * Bilan d'un menu. `previous` : plat du dimanche précédent (déjeuner de lundi).
 */
export function analyzeMenu(
  menu: Menu, recipes: Map<string, Recipe>, ingredients: Map<string, Ingredient>, scale: PortionScale = NO_SCALE,
  options: { previous?: (Pick<MenuDay, 'recipe_id' | 'include_leftovers'> & Partial<MenuDay>) | null; avoided?: string[] | null } = {},
): MenuReport {
  const needs = scale.needs
  const configured = needs.adjust && needs.people.length > 0
  const people = configured ? needs.people : [{ name: 'Une part', kcal: 0 }]
  const shares = configured ? personShares(needs) : [1]
  const featCache = new Map<string, RecipeFeatures>()
  const feats = (r: Recipe) => {
    let f = featCache.get(r.id)
    if (!f) { f = recipeFeatures(r, ingredients, needs, ''); featCache.set(r.id, f) }
    return f
  }

  // Une assiette « moyenne » d'un jour : portions réellement cuisinées, arrondis compris
  const plate = (d: Pick<MenuDay, 'servings' | 'include_leftovers'>, r: Recipe): Nutrition & { estimated: string[] } => {
    const members = Math.min(d.servings, baseServings(d, scale.household))
    const cooked = members * scale.factor(r) + Math.max(0, d.servings - members) * scale.guestFactor(r)
    const n = recipeNutrition(r, ingredients, cooked > 0 ? cooked : r.servings, { rounded: true })
    const f = scale.factor(r)
    return { kcal: n.kcal * f, protein: n.protein * f, carbs: n.carbs * f, fat: n.fat * f, fiber: n.fiber * f, estimated: n.estimated }
  }
  const meal = (d: Pick<MenuDay, 'servings' | 'include_leftovers'>, r: Recipe): MealInfo => {
    const p = plate(d, r)
    return { recipe: r, kcal: shares.map((s) => p.kcal * s) }
  }

  // Jours : déjeuner = plat de la veille (si « 2 portions pour le lendemain »), dîner = plat du jour
  menu = { ...menu, days: menu.days.map(asServed) }
  const previous = options.previous && !options.previous.skipped
    ? { ...options.previous, servings: options.previous.servings ?? baseServings(options.previous, scale.household) }
    : null
  const days: DayInfo[] = menu.days.map((d, i) => {
    const prevDay = i > 0 ? menu.days[i - 1] : previous
    const prevRecipe = prevDay?.include_leftovers && prevDay.recipe_id ? recipes.get(prevDay.recipe_id) : undefined
    const r = d.recipe_id ? recipes.get(d.recipe_id) : undefined
    const lunch = prevRecipe && prevDay ? meal(prevDay, prevRecipe) : null
    const dinner = r ? meal(d, r) : null
    const total = shares.map((_, k) => (lunch && dinner ? lunch.kcal[k] + dinner.kcal[k] : null))
    return { date: d.day, lunch, dinner, total }
  })

  const peopleInfo: PersonInfo[] = configured
    ? people.map((p, k) => {
      const target = p.kcal * needs.share
      const totals = days.map((d) => d.total[k]).filter((x): x is number => x !== null)
      const average = totals.length ? totals.reduce((a, b) => a + b, 0) / totals.length : null
      const worst = totals.length ? Math.max(...totals.map((t) => Math.abs(t / target - 1))) : null
      return { name: p.name, target, average, deviation: average !== null ? average / target - 1 : null, worstDay: worst }
    })
    : []

  // Semaine : chaque plat = dîner + déjeuner du lendemain (si coché), pour une personne moyenne
  let meals = 0
  const sum = { kcal: 0, protein: 0, carbs: 0, fat: 0, fiber: 0, veg: 0 }
  const pnns: PnnsInfo = { fishMeals: 0, fattyFishMeals: 0, legumeMeals: 0, redMeatCooked: 0, charcuterie: 0, wholeGrainDishes: 0 }
  const plants = new Set<string>()
  const proteins: string[] = []
  const classes: ProteinClass[] = []
  const starches: string[] = []
  const flavors: Flavor[] = []
  const families: string[] = []
  const estimated = new Set<string>()
  for (const d of menu.days) {
    const r = d.recipe_id ? recipes.get(d.recipe_id) : undefined
    if (!r) continue
    const f = feats(r)
    const p = plate(d, r)
    const m = d.include_leftovers ? 2 : 1
    const factor = scale.factor(r)
    meals += m
    sum.kcal += m * p.kcal; sum.protein += m * p.protein; sum.carbs += m * p.carbs; sum.fat += m * p.fat; sum.fiber += m * p.fiber
    sum.veg += m * f.vegG * factor
    if (isFishMeal(f)) pnns.fishMeals += m
    if (isFattyFishMeal(f)) pnns.fattyFishMeals += m
    if (isLegumeMeal(f)) pnns.legumeMeals += m
    pnns.redMeatCooked += m * f.redMeatG * factor * TARGETS.meatCookingYield
    pnns.charcuterie += m * f.charcuterieG * factor
    if (isWholeGrain(f)) pnns.wholeGrainDishes++
    for (const x of f.plants) plants.add(x)
    if (f.mainProtein) proteins.push(f.mainProtein)
    if (f.proteinClass) classes.push(f.proteinClass)
    if (f.starch !== 'aucun') starches.push(f.starch)
    flavors.push(f.flavor)
    if (r.family) families.push(r.family)
    for (const e of p.estimated) estimated.add(e)
  }
  const week: WeekNutrition = {
    meals, kcal: sum.kcal, protein: sum.protein, carbs: sum.carbs, fat: sum.fat, fiber: sum.fiber,
    shares: energyShares({ kcal: sum.kcal, protein: sum.protein, carbs: sum.carbs, fat: sum.fat, fiber: sum.fiber }),
    kcalPerMeal: meals ? sum.kcal / meals : 0,
    proteinPerMeal: meals ? sum.protein / meals : 0,
    fiberPerMeal: meals ? sum.fiber / meals : 0,
    vegPerMeal: meals ? sum.veg / meals : 0,
  }
  const diversity: DiversityInfo = {
    plants: [...plants].sort((a, b) => a.localeCompare(b, 'fr')),
    proteins, proteinClasses: classes, starches, flavors, families,
  }
  const avoided = new Set(options.avoided ?? [])
  return { configured, people: peopleInfo, days, week, pnns, diversity, checks: buildChecks(configured, peopleInfo, week, pnns, diversity, needs, avoided), estimated: [...estimated] }
}

function buildChecks(
  configured: boolean, people: PersonInfo[], w: WeekNutrition, pnns: PnnsInfo, div: DiversityInfo, needs: Needs, avoided: Set<string>,
): Check[] {
  const share = needs.share
  const out: Check[] = []
  if (!w.meals) return out
  if (configured) {
    for (const p of people) {
      if (p.average === null || p.deviation === null) continue
      const ok = Math.abs(p.deviation) <= 0.03
      out.push({
        id: `kcal-${p.name}`, label: `Énergie : ${p.name}`, status: ok ? 'ok' : 'warn',
        detail: `${fmt(p.average)} kcal par jour sur le déjeuner et le dîner, pour ${fmt(p.target)} visées (${p.deviation >= 0 ? '+' : ''}${(p.deviation * 100).toFixed(1).replace('.', ',')} %).`,
      })
    }
  } else {
    out.push({ id: 'kcal', label: 'Énergie', status: 'info', detail: `${fmt(w.kcalPerMeal)} kcal par part en moyenne. Indiquez vos besoins dans les réglages pour des portions ajustées à chacun.` })
  }
  const [pLo, pHi] = TARGETS.macros.protein
  const [cLo, cHi] = TARGETS.macros.carbs
  const [fLo, fHi] = TARGETS.macros.fat
  const s = w.shares
  const macrosOk = s.protein >= pLo && s.protein <= pHi && s.carbs >= cLo && s.carbs <= cHi && s.fat >= fLo && s.fat <= fHi
  out.push({
    id: 'macros', label: 'Protéines, glucides, lipides', status: macrosOk ? 'ok' : 'warn',
    detail: `Protéines ${pct(s.protein)} (repère ${pLo} à ${pHi} %), glucides ${pct(s.carbs)} (${cLo} à ${cHi} %), lipides ${pct(s.fat)} (${fLo} à ${fHi} %) de l'énergie.`,
  })
  const fiberDay = fiberPerDay(needs)
  const fiberTarget = (fiberDay * share) / 2
  out.push({
    id: 'fibres', label: 'Fibres', status: w.fiberPerMeal >= fiberTarget * TARGETS.fiberTolerance ? 'ok' : 'warn',
    detail: `${w.fiberPerMeal.toFixed(1).replace('.', ',')} g par repas (repère : ${fiberTarget.toFixed(1).replace('.', ',')} g, pour ${Math.round(fiberDay)} g sur la journée).`,
  })
  out.push({
    id: 'legumes', label: 'Légumes', status: w.vegPerMeal >= TARGETS.vegPerMeal * TARGETS.vegTolerance ? 'ok' : 'warn',
    detail: `${fmt(w.vegPerMeal)} g par repas (repère : ${TARGETS.vegPerMeal} g, soit 3 des 5 fruits et légumes du jour).`,
  })
  const noFish = avoided.has('groupe:poisson')
  out.push({
    id: 'poisson', label: 'Poisson', status: noFish ? 'info' : pnns.fishMeals >= TARGETS.fishMeals && pnns.fattyFishMeals >= TARGETS.fattyFishMeals ? 'ok' : 'warn',
    detail: noFish ? 'Évité dans vos réglages.' : `${pnns.fishMeals} repas de poisson ou fruits de mer, dont ${pnns.fattyFishMeals} de poisson gras (repère : 2 par semaine, dont 1 gras).`,
  })
  out.push({
    id: 'legumineuses', label: 'Légumes secs', status: pnns.legumeMeals >= TARGETS.legumeMeals ? 'ok' : 'warn',
    detail: `${pnns.legumeMeals} repas avec lentilles, pois chiches ou haricots (repère : au moins 2 par semaine).`,
  })
  out.push({
    id: 'viande', label: 'Viande rouge et charcuterie', status: pnns.redMeatCooked <= TARGETS.redMeatCooked && pnns.charcuterie <= TARGETS.charcuterie ? 'ok' : 'warn',
    detail: `${fmt(pnns.redMeatCooked)} g de viande hors volaille (cuite, repère : 500 g au plus) et ${fmt(pnns.charcuterie)} g de charcuterie (150 g au plus) par personne.`,
  })
  const distinctProteins = new Set(div.proteins).size
  const distinctStarches = new Set(div.starches).size
  const distinctFlavors = new Set(div.flavors).size
  out.push({
    id: 'variete', label: 'Variété', status: div.plants.length >= TARGETS.plantsPerWeek && distinctProteins >= Math.min(6, div.proteins.length) ? 'ok' : 'warn',
    detail: `${div.plants.length} végétaux différents, ${distinctProteins} sources de protéines, ${distinctStarches} féculents et ${distinctFlavors} cuisines différentes.`,
  })
  return out
}
