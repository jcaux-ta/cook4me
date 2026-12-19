import type { Ingredient, Recipe } from './types'
import { canMake } from './meta'
import { isRecipeAllowed } from './avoid'
import { effectiveUnit, ingredientCost, pieceGramsOf, recipeCost, scaleQuantity, toBaseAmount } from './quantities'
import { NO_SCALE, makePortionScale, type PortionScale } from './portions'
import { planWeek, type PlanOptions, type PlanResult } from './planner'

export { isMenuCandidate } from './planner'

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------

export interface PantryItem {
  id: string
  ingredient_id: string | null
  name: string | null
  quantity: number | null
  unit: string | null
  location: 'frigo' | 'placard' | 'congelateur'
  origin: 'manuel' | 'reste_paquet'
  expires_on: string | null
}

export interface MenuDay {
  day: string // AAAA-MM-JJ
  recipe_id: string | null
  servings: number
  guests: number
  include_leftovers: boolean
  locked: boolean
  /** Repas sauté (restaurant, chez des amis…) : le plat reste noté mais ne compte plus (courses, budget, équilibre) */
  skipped?: boolean
}

/** Le jour tel qu'il est mangé : un repas sauté n'a pas de plat (ni de restes pour le lendemain midi). */
export function asServed<T extends Pick<MenuDay, 'recipe_id'> & { skipped?: boolean }>(d: T): T {
  return d.skipped ? { ...d, recipe_id: null } : d
}

export interface Menu {
  id?: string
  week_start: string
  cake_recipe_id: string | null
  no_cake: boolean
  cake_servings: number | null
  status: 'brouillon' | 'valide' | 'termine'
  /** montant réel du ticket, une fois les courses faites */
  receipt_amount?: number | null
  days: MenuDay[]
}

export interface MenuHistory {
  /** recettes servies dans les 4 semaines précédentes */
  recentRecipeIds: Set<string>
  /** gâteaux des semaines précédentes, du plus récent au plus ancien */
  pastCakeIds: string[]
  /** semaines écoulées depuis le dernier passage de chaque recette (1 = la semaine d'avant) */
  weeksAgo?: Map<string, number>
  /** dimanche de la semaine précédente : son plat fait le déjeuner de lundi */
  previousSunday?: (Pick<MenuDay, 'recipe_id' | 'include_leftovers'> & Partial<MenuDay>) | null
}

/** Réglages de la génération (budget, appareils, aliments évités, besoins du foyer…) */
export type GenerateOptions = PlanOptions

// ---------------------------------------------------------------------------
// Dates
// ---------------------------------------------------------------------------

export function toISODate(d: Date): string {
  const y = d.getFullYear()
  const m = String(d.getMonth() + 1).padStart(2, '0')
  const day = String(d.getDate()).padStart(2, '0')
  return `${y}-${m}-${day}`
}

export function parseISODate(s: string): Date {
  const [y, m, d] = s.split('-').map(Number)
  return new Date(y, m - 1, d)
}

export function mondayOf(d: Date): string {
  const x = new Date(d.getFullYear(), d.getMonth(), d.getDate())
  const dow = (x.getDay() + 6) % 7 // lundi = 0
  x.setDate(x.getDate() - dow)
  return toISODate(x)
}

export function addDays(iso: string, n: number): string {
  const d = parseISODate(iso)
  d.setDate(d.getDate() + n)
  return toISODate(d)
}

/** Semaine affichée par défaut : le week-end, on prépare plutôt la semaine suivante. */
export function defaultWeek(today = new Date()): string {
  const dow = (today.getDay() + 6) % 7
  return dow >= 5 ? addDays(mondayOf(today), 7) : mondayOf(today)
}

export const DAY_NAMES = ['Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche']

/** Parts « normales » d'un jour : le foyer au dîner + le foyer au déjeuner du lendemain (si coché). */
export function baseServings(day: Pick<MenuDay, 'include_leftovers'>, household = 2): number {
  return day.include_leftovers ? household * 2 : household
}

/** « On reçoit X personnes » : invités + le foyer + ses parts pour le lendemain. */
export function servingsForGuests(guests: number, includeLeftovers: boolean, household = 2): number {
  return guests + household + (includeLeftovers ? household : 0)
}

/**
 * Parts des jours que l'on (re)génère, d'après la taille actuelle du foyer : un menu fait avant un changement
 * dans les réglages (une personne en plus, par exemple) repart sur les bonnes parts. Les jours verrouillés ne
 * changent pas. Pour un seul jour (« Autre »), les parts ajoutées à la main sont gardées : seules des parts
 * en dessous de ce qu'il faut au foyer sont remontées.
 */
export function refreshParts(days: MenuDay[], household: number, onlyDay?: number): MenuDay[] {
  return days.map((d, i) => {
    if (d.locked || (onlyDay !== undefined && i !== onlyDay)) return d
    const target = servingsForGuests(d.guests, d.include_leftovers, household)
    if (d.servings === target || (onlyDay !== undefined && d.servings > target)) return d
    return { ...d, servings: target }
  })
}

export function emptyWeek(weekStart: string, household = 2): MenuDay[] {
  return Array.from({ length: 7 }, (_, i) => ({
    day: addDays(weekStart, i), recipe_id: null, servings: household * 2, guests: 0, include_leftovers: true, locked: false,
  }))
}

// ---------------------------------------------------------------------------
// Coût de la semaine : au paquet entier, frigo déduit
// ---------------------------------------------------------------------------

export interface CostLine {
  ingredient: Ingredient
  /** besoin total, unité de base */
  need: number
  /** pris dans le frigo / placard */
  fromPantry: number
  /** à acheter */
  toBuy: number
  packs: number | null
  cost: number
  /** ce qui restera du paquet */
  leftover: number
}

export interface WeekCost {
  /** coût des ingrédients principaux, au paquet entier */
  main: number
  /** produits de base, en petite part par recette */
  staples: number
  total: number
  lines: CostLine[]
}

export interface Portion { recipe: Recipe; servings: number }

/** Part d'une pièce vendue à l'unité en dessous de laquelle on n'en achète pas une de plus. */
export const SMALL_EXTRA = 0.35

export function weekCost(portions: Portion[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], coefficient = 1): WeekCost {
  const need = new Map<string, number>()
  let staples = 0
  for (const { recipe, servings } of portions) {
    const ratio = servings / (recipe.servings || 4)
    for (const ri of recipe.ingredients) {
      const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
      if (!ing) continue
      const unit = effectiveUnit(ri, ing)
      const base = toBaseAmount(scaleQuantity(ri.quantity, unit, ratio, ing.is_seasoning, pieceGramsOf(ing)), unit, ing)
      if (ing.is_staple) {
        staples += ingredientCost(base, ing, coefficient) ?? 0
        continue
      }
      need.set(ing.id, (need.get(ing.id) ?? 0) + base)
    }
  }
  const stock = pantryStock(pantry)
  const lines: CostLine[] = []
  let main = 0
  for (const [id, n] of need) {
    const ing = ingredients.get(id)!
    const fromPantry = Math.min(n, stock.get(id) ?? 0)
    const toBuy = Math.max(0, n - fromPantry)
    let packs: number | null = null
    let bought = toBuy
    if (toBuy > 0 && ing.pack_size) {
      packs = Math.ceil(toBuy / ing.pack_size - 1e-9)
      // Vendu à l'unité (boîte de conserve, botte, citron…) : pour un petit dépassement
      // (2,25 boîtes quand les parts sont un peu plus grosses), on n'ouvre pas une boîte de plus
      if (ing.pack_size === 1 && ing.unit === 'piece' && packs > 1 && packs - toBuy > 1 - SMALL_EXTRA) packs -= 1
      bought = packs * ing.pack_size
    } else if (toBuy > 0 && ing.unit === 'piece' && !ing.piece_weight) {
      // À l'unité : on achète des pièces entières
      bought = Math.ceil(toBuy - 1e-9)
    }
    const cost = toBuy > 0 ? ingredientCost(bought, ing, coefficient) ?? 0 : 0
    main += cost
    lines.push({ ingredient: ing, need: n, fromPantry, toBuy, packs, cost, leftover: bought - toBuy })
  }
  lines.sort((a, b) => a.ingredient.aisle.localeCompare(b.ingredient.aisle, 'fr') || a.ingredient.name.localeCompare(b.ingredient.name, 'fr'))
  return { main, staples, total: main + staples, lines }
}

function pantryStock(pantry: PantryItem[]): Map<string, number> {
  const m = new Map<string, number>()
  for (const p of pantry) {
    if (!p.ingredient_id || p.quantity === null || p.quantity <= 0) continue
    m.set(p.ingredient_id, (m.get(p.ingredient_id) ?? 0) + p.quantity)
  }
  return m
}

/** Portions de la fiche pour les parts d'un jour : le foyer (portions ajustées) et les invités. */
export function dayPortions(d: MenuDay, r: Recipe, scale: PortionScale = NO_SCALE): { members: number; extra: number; household: number; guests: number } {
  const members = Math.min(d.servings, baseServings(d, scale.household))
  const extra = Math.max(0, d.servings - members)
  const household = members * scale.factor(r)
  return { members, extra, household, guests: extra * scale.guestFactor(r) }
}

/** Portions qui comptent dans le budget (hors invités) et portions réelles. */
export function menuPortions(menu: Menu, recipes: Map<string, Recipe>, withGuests: boolean, scale: PortionScale = NO_SCALE): Portion[] {
  const out: Portion[] = []
  for (const d of menu.days) {
    const r = d.recipe_id && !d.skipped ? recipes.get(d.recipe_id) : undefined
    if (!r) continue
    const p = dayPortions(d, r, scale)
    out.push({ recipe: r, servings: p.household + (withGuests ? p.guests : 0) })
  }
  const cake = !menu.no_cake && menu.cake_recipe_id ? recipes.get(menu.cake_recipe_id) : undefined
  if (cake) out.push({ recipe: cake, servings: menu.cake_servings ?? cake.servings })
  return out
}

export interface MenuBudget {
  /** recettes + gâteau, hors invités : c'est ce qui compte pour le plafond */
  budget: WeekCost
  /** avec les invités */
  real: WeekCost
  guestsExtra: number
  /** surplus par jour (pour « +18 € pour les invités de samedi ») */
  guestsByDay: { day: string; extra: number }[]
}

export function menuBudget(
  menu: Menu, recipes: Map<string, Recipe>, ingredients: Map<string, Ingredient>, pantry: PantryItem[], coefficient = 1, scale: PortionScale = NO_SCALE,
): MenuBudget {
  const budget = weekCost(menuPortions(menu, recipes, false, scale), ingredients, pantry, coefficient)
  const real = weekCost(menuPortions(menu, recipes, true, scale), ingredients, pantry, coefficient)
  const guestsByDay: { day: string; extra: number }[] = []
  for (const d of menu.days) {
    const r = d.recipe_id && !d.skipped ? recipes.get(d.recipe_id) : undefined
    if (!r) continue
    const p = dayPortions(d, r, scale)
    if (p.extra <= 0) continue
    const extra = recipeCost(r, ingredients, p.household + p.guests, coefficient).total - recipeCost(r, ingredients, p.household, coefficient).total
    guestsByDay.push({ day: d.day, extra })
  }
  return { budget, real, guestsExtra: Math.max(0, real.total - budget.total), guestsByDay }
}

// ---------------------------------------------------------------------------
// Génération (algorithme v2 : voir src/lib/planner)
// ---------------------------------------------------------------------------

function pantryHits(r: Recipe, pantryIds: Set<string>, ingredients: Map<string, Ingredient>): number {
  let n = 0
  for (const ri of r.ingredients) {
    if (!ri.ingredient_id || !pantryIds.has(ri.ingredient_id)) continue
    if (ingredients.get(ri.ingredient_id)?.is_staple) continue
    n++
  }
  return n
}

function pickCake(cakes: Recipe[], history: MenuHistory, pantryIds: Set<string>, ingredients: Map<string, Ingredient>, rand: () => number, exclude?: string | null): Recipe | null {
  const pool = cakes.filter((c) => !c.hidden && !c.archived && c.id !== exclude)
  if (!pool.length) return null
  const pinned = pool.find((c) => c.pinned)
  if (pinned) return pinned
  // Rotation : d'abord ceux jamais faits ou faits il y a le plus longtemps, puis ceux qui utilisent le frigo
  const rank = (c: Recipe) => {
    const idx = history.pastCakeIds.indexOf(c.id)
    const age = idx === -1 ? 100 : idx
    return age * 10 + pantryHits(c, pantryIds, ingredients) * 3 + (c.liked ? 2 : 0) - (c.disliked ? 8 : 0) + rand()
  }
  return [...pool].sort((a, b) => rank(b) - rank(a))[0]
}

function cakePool(all: Recipe[], ingredients: Map<string, Ingredient>, equipment?: string[] | null, avoided?: string[] | null): Recipe[] {
  return all.filter((r) => r.kind === 'gateau' && canMake(r, equipment) && isRecipeAllowed(r, avoided, ingredients))
}

/** Parts du foyer et portions ajustées, d'après les réglages. */
export function scaleFor(opts: Pick<GenerateOptions, 'people' | 'menuShare' | 'adjustPortions'>, ingredients: Map<string, Ingredient>): PortionScale {
  return makePortionScale(opts.people, opts.menuShare, opts.adjustPortions, ingredients)
}

export interface MenuPlan {
  menu: Menu
  plan: PlanResult
}

/**
 * Compose (ou complète) le menu d'une semaine avec l'algorithme v2.
 * Les jours verrouillés (`locked`) sont gardés ; les recettes épinglées sont placées au jour qui
 * leur va le mieux et deviennent gardées. Avec `onlyDay`, seul ce jour change.
 */
export function planMenu(
  base: Menu, all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory,
  opts: GenerateOptions, season: string, onlyDay?: number, scale: PortionScale = scaleFor(opts, ingredients),
): MenuPlan {
  const rand = opts.random ?? Math.random
  const byId = new Map(all.map((r) => [r.id, r]))
  const daysIn = base.days.length === 7 ? base.days : emptyWeek(base.week_start, scale.household)
  const pantryIds = new Set(pantry.filter((p) => p.ingredient_id && (p.quantity ?? 1) > 0).map((p) => p.ingredient_id!))

  // Gâteau d'abord : son coût compte dans le budget de la semaine (jamais remplacé pour le budget)
  let cakeId = base.no_cake ? null : base.cake_recipe_id
  const cakeOk = (id: string | null) => {
    const c = id ? byId.get(id) : undefined
    return !!c && c.kind === 'gateau' && !c.archived && canMake(c, opts.equipment) && isRecipeAllowed(c, opts.avoided, ingredients)
  }
  if (!base.no_cake && (onlyDay === undefined || !cakeOk(cakeId))) {
    cakeId = pickCake(cakePool(all, ingredients, opts.equipment, opts.avoided), history, pantryIds, ingredients, rand)?.id ?? null
  }
  const cake = cakeId ? byId.get(cakeId) ?? null : null
  const cakeServings = cake ? base.cake_servings ?? cake.servings : null

  const withIds = (ids: (string | null)[]): Menu => ({
    ...base, cake_recipe_id: cakeId, cake_servings: cakeServings,
    days: daysIn.map((d, i) => ({ ...d, recipe_id: ids[i] })),
  })
  const plan = planWeek(
    { base, days: daysIn, recipes: all, ingredients, pantry, history, options: opts, season, onlyDay, cake, cakeServings },
    (ids) => weekCost(menuPortions(withIds(ids), byId, false, scale), ingredients, pantry, opts.coefficient).total,
  )
  const pinned = new Set(plan.pinnedDays)
  // Les repas sautés gardent leur plat (il revient si on annule)
  const ids = plan.ids.map((id, i) => (daysIn[i].skipped ? daysIn[i].recipe_id : id))
  const menu: Menu = {
    ...withIds(ids),
    days: daysIn.map((d, i) => ({ ...d, recipe_id: ids[i], locked: d.locked || pinned.has(i) })),
  }
  return { menu, plan }
}

/** Compose (ou complète) le menu d'une semaine ; voir `planMenu`. */
export function generateMenu(
  base: Menu, all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory,
  opts: GenerateOptions, season: string, onlyDay?: number,
): Menu {
  return planMenu(base, all, ingredients, pantry, history, opts, season, onlyDay).menu
}

/** Change le gâteau de la semaine (le suivant dans la rotation). */
export function nextCake(
  menu: Menu, all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory,
  equipment?: string[] | null, avoided?: string[] | null,
): string | null {
  const cakes = cakePool(all, ingredients, equipment, avoided).filter((r) => !r.hidden)
  if (!cakes.length) return null
  const pantryIds = new Set(pantry.map((p) => p.ingredient_id).filter(Boolean) as string[])
  const h = { ...history, pastCakeIds: menu.cake_recipe_id ? [menu.cake_recipe_id, ...history.pastCakeIds] : history.pastCakeIds }
  const unpinned = cakes.map((c) => ({ ...c, pinned: false }))
  return pickCake(unpinned, h, pantryIds, ingredients, Math.random, menu.cake_recipe_id)?.id ?? menu.cake_recipe_id
}
