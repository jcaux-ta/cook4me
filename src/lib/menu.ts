import type { Ingredient, Recipe } from './types'
import { canMake } from './meta'
import { effectiveUnit, ingredientCost, recipeCost, scaleQuantity, toBaseAmount } from './quantities'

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
}

export interface GenerateOptions {
  budgetTarget: number
  budgetCap: number
  coefficient: number
  /** appareils qu'on a (null = pas renseigné : tout est permis) */
  equipment?: string[] | null
  /** pour des tests reproductibles */
  random?: () => number
}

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

/** Portions « normales » d'un jour : nous 2 au dîner + 2 pour le déjeuner du lendemain (si coché). */
export function baseServings(day: Pick<MenuDay, 'include_leftovers'>): number {
  return day.include_leftovers ? 4 : 2
}

/** « On reçoit X personnes » : invités + nous 2 + 2 portions pour le lendemain. */
export function servingsForGuests(guests: number, includeLeftovers: boolean): number {
  return guests + 2 + (includeLeftovers ? 2 : 0)
}

export function emptyWeek(weekStart: string): MenuDay[] {
  return Array.from({ length: 7 }, (_, i) => ({
    day: addDays(weekStart, i), recipe_id: null, servings: 4, guests: 0, include_leftovers: true, locked: false,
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

export function weekCost(portions: Portion[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], coefficient = 1): WeekCost {
  const need = new Map<string, number>()
  let staples = 0
  for (const { recipe, servings } of portions) {
    const ratio = servings / (recipe.servings || 4)
    for (const ri of recipe.ingredients) {
      const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
      if (!ing) continue
      const unit = effectiveUnit(ri, ing)
      const base = toBaseAmount(scaleQuantity(ri.quantity, unit, ratio, ing.is_seasoning), unit, ing)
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

/** Portions qui comptent dans le budget (hors invités) et portions réelles. */
export function menuPortions(menu: Menu, recipes: Map<string, Recipe>, withGuests: boolean): Portion[] {
  const out: Portion[] = []
  for (const d of menu.days) {
    const r = d.recipe_id ? recipes.get(d.recipe_id) : undefined
    if (!r) continue
    out.push({ recipe: r, servings: withGuests ? d.servings : Math.min(d.servings, baseServings(d)) })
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

export function menuBudget(menu: Menu, recipes: Map<string, Recipe>, ingredients: Map<string, Ingredient>, pantry: PantryItem[], coefficient = 1): MenuBudget {
  const budget = weekCost(menuPortions(menu, recipes, false), ingredients, pantry, coefficient)
  const real = weekCost(menuPortions(menu, recipes, true), ingredients, pantry, coefficient)
  const guestsByDay: { day: string; extra: number }[] = []
  for (const d of menu.days) {
    const r = d.recipe_id ? recipes.get(d.recipe_id) : undefined
    const base = baseServings(d)
    if (!r || d.servings <= base) continue
    const extra = recipeCost(r, ingredients, d.servings, coefficient).total - recipeCost(r, ingredients, base, coefficient).total
    guestsByDay.push({ day: d.day, extra })
  }
  return { budget, real, guestsExtra: Math.max(0, real.total - budget.total), guestsByDay }
}

// ---------------------------------------------------------------------------
// Génération (règles v1)
// ---------------------------------------------------------------------------

const CATEGORY_TARGET: Record<string, number> = { viande: 3, poisson: 2, vegetarien: 2 }

const PRODUCE_AISLES = new Set(['Fruits et légumes', 'Surgelés'])

function vegGrams(r: Recipe, ingredients: Map<string, Ingredient>): number {
  let g = 0
  for (const ri of r.ingredients) {
    const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
    if (!ing || !PRODUCE_AISLES.has(ing.aisle) || ing.unit !== 'g') continue
    if (/poisson|colin|cabillaud|saumon|crevette/i.test(ing.name)) continue
    g += ri.quantity ?? 0
  }
  return g
}

function pantryHits(r: Recipe, pantryIds: Set<string>, ingredients: Map<string, Ingredient>): number {
  let n = 0
  for (const ri of r.ingredients) {
    if (!ri.ingredient_id || !pantryIds.has(ri.ingredient_id)) continue
    if (ingredients.get(ri.ingredient_id)?.is_staple) continue
    n++
  }
  return n
}

export function isMenuCandidate(r: Recipe): boolean {
  return r.kind === 'recette' && !r.hidden && !r.archived && r.reheats
}

interface Ctx {
  recipes: Recipe[]
  byId: Map<string, Recipe>
  ingredients: Map<string, Ingredient>
  pantryIds: Set<string>
  history: MenuHistory
  season: string
  opts: GenerateOptions
  rand: () => number
  costOf: Map<string, number>
  targetPerRecipe: number
}

function scoreCandidate(ctx: Ctx, r: Recipe, i: number, days: (Recipe | null)[]): number | null {
  const prev = i > 0 ? days[i - 1] : null
  const next = i < 6 ? days[i + 1] : null
  if (days.some((d, k) => k !== i && d?.id === r.id)) return null
  // Jamais deux plats de la même famille d'affilée
  if (r.family && (prev?.family === r.family || next?.family === r.family)) return null

  let s = ctx.rand() * 3
  // Variété : une même famille au plus une fois par semaine si possible
  if (r.family && days.some((d, k) => k !== i && d?.family === r.family)) s -= 5
  if (r.liked) s += 2
  if (r.disliked) s -= 5 // « Bof » : rarement choisie
  if (r.seasons.includes(ctx.season)) s += 1.5
  s += Math.min(3, pantryHits(r, ctx.pantryIds, ctx.ingredients)) * 2

  // Alternance viande / poisson / végétarien
  const counts: Record<string, number> = {}
  days.forEach((d, k) => { if (d && k !== i && d.category) counts[d.category] = (counts[d.category] ?? 0) + 1 })
  if (r.category && prev?.category === r.category) s -= 3
  if (r.category && next?.category === r.category) s -= 3
  if (r.category && (counts[r.category] ?? 0) >= (CATEGORY_TARGET[r.category] ?? 2)) s -= 4

  // Féculents et légumes équilibrés
  if (r.starch && r.starch !== 'aucun' && (prev?.starch === r.starch || next?.starch === r.starch)) s -= 2
  const sameStarch = days.filter((d, k) => d && k !== i && d.starch === r.starch).length
  if (sameStarch >= 2) s -= 2
  s += Math.min(1.5, vegGrams(r, ctx.ingredients) / 400)

  // Budget : on vise l'objectif
  const c = ctx.costOf.get(r.id) ?? 0
  if (c > ctx.targetPerRecipe) s -= (c - ctx.targetPerRecipe) / 1.5
  return s
}

function pick(ctx: Ctx, i: number, days: (Recipe | null)[], filter: (r: Recipe) => boolean = () => true): Recipe | null {
  const tries: ((r: Recipe) => boolean)[] = [
    (r) => !ctx.history.recentRecipeIds.has(r.id),
    () => true, // si on manque de recettes, on relâche la règle des 4 semaines
  ]
  for (const ok of tries) {
    let best: Recipe | null = null
    let bestScore = -Infinity
    for (const r of ctx.recipes) {
      if (!filter(r) || !ok(r)) continue
      const s = scoreCandidate(ctx, r, i, days)
      if (s !== null && s > bestScore) { best = r; bestScore = s }
    }
    if (best) return best
  }
  return null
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

function makeCtx(all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory, opts: GenerateOptions, season: string): Ctx {
  const recipes = all.filter((r) => isMenuCandidate(r) && canMake(r, opts.equipment))
  const costOf = new Map(recipes.map((r) => [r.id, recipeCost(r, ingredients, 4, opts.coefficient).total]))
  return {
    recipes, byId: new Map(all.map((r) => [r.id, r])), ingredients,
    pantryIds: new Set(pantry.filter((p) => p.ingredient_id && (p.quantity ?? 1) > 0).map((p) => p.ingredient_id!)),
    history, season, opts, rand: opts.random ?? Math.random, costOf,
    targetPerRecipe: opts.budgetTarget / 7.5,
  }
}

/**
 * Génère (ou complète) le menu d'une semaine.
 * Les jours verrouillés (`locked`) sont gardés ; les recettes épinglées sont placées en premier.
 */
export function generateMenu(
  base: Menu, all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory,
  opts: GenerateOptions, season: string, onlyDay?: number,
): Menu {
  const ctx = makeCtx(all, ingredients, pantry, history, opts, season)
  const daysIn = base.days.length === 7 ? base.days : emptyWeek(base.week_start)
  const days: (Recipe | null)[] = daysIn.map((d) => (d.recipe_id ? ctx.byId.get(d.recipe_id) ?? null : null))
  const keep = daysIn.map((d, i) => (onlyDay !== undefined ? i !== onlyDay : d.locked) && days[i] !== null)
  const locked = daysIn.map((d) => d.locked)
  for (let i = 0; i < 7; i++) if (!keep[i]) days[i] = null

  if (onlyDay === undefined) {
    // 1. Recettes épinglées d'abord, sur des jours libres et sans casser la règle des familles
    const pinned = ctx.recipes.filter((r) => r.pinned && !days.some((d) => d?.id === r.id))
    for (const r of pinned) {
      const free = [0, 1, 2, 3, 4, 5, 6].filter((i) => !days[i])
      const ok = free.find((i) => !(r.family && (days[i - 1]?.family === r.family || days[i + 1]?.family === r.family))) ?? free[0]
      if (ok === undefined) break
      days[ok] = r
      locked[ok] = true
    }
  }

  // 2. Les autres jours, dans un ordre mélangé pour varier
  const order = [0, 1, 2, 3, 4, 5, 6].filter((i) => !days[i]).sort(() => ctx.rand() - 0.5)
  for (const i of order) days[i] = pick(ctx, i, days)

  // 3. Gâteau : l'épinglé, sinon la rotation (jamais remplacé pour le budget)
  let cakeId = base.cake_recipe_id
  if (!base.no_cake && (onlyDay === undefined || !cakeId)) {
    const keepCake = cakeId && ctx.byId.get(cakeId) && onlyDay !== undefined
    if (!keepCake) cakeId = pickCake(all.filter((r) => r.kind === 'gateau' && canMake(r, opts.equipment)), history, ctx.pantryIds, ingredients, ctx.rand)?.id ?? null
  }

  const out: Menu = {
    ...base,
    cake_recipe_id: base.no_cake ? null : cakeId,
    cake_servings: cakeId ? base.cake_servings ?? ctx.byId.get(cakeId)?.servings ?? null : null,
    days: daysIn.map((d, i) => ({ ...d, recipe_id: days[i]?.id ?? null, locked: locked[i] || (onlyDay === undefined ? d.locked : d.locked) })),
  }

  // 4. Budget : tant que le plafond est dépassé, on remplace la recette non imposée la plus chère
  for (let guard = 0; guard < 14; guard++) {
    const total = weekCost(menuPortions(out, ctx.byId, false), ingredients, pantry, opts.coefficient).total
    if (total <= opts.budgetCap) break
    const candidates = out.days
      .map((d, i) => ({ i, r: days[i], d }))
      .filter((x) => x.r && !x.d.locked && (onlyDay === undefined || x.i === onlyDay))
      .sort((a, b) => (ctx.costOf.get(b.r!.id) ?? 0) - (ctx.costOf.get(a.r!.id) ?? 0))
    let replaced = false
    for (const c of candidates) {
      const current = ctx.costOf.get(c.r!.id) ?? 0
      const cheaper = pick(ctx, c.i, days, (r) => (ctx.costOf.get(r.id) ?? 0) < current - 0.5)
      if (cheaper) {
        days[c.i] = cheaper
        out.days[c.i] = { ...out.days[c.i], recipe_id: cheaper.id }
        replaced = true
        break
      }
    }
    if (!replaced) break
  }
  return out
}

/** Change le gâteau de la semaine (le suivant dans la rotation). */
export function nextCake(menu: Menu, all: Recipe[], ingredients: Map<string, Ingredient>, pantry: PantryItem[], history: MenuHistory, equipment?: string[] | null): string | null {
  const cakes = all.filter((r) => r.kind === 'gateau' && !r.hidden && canMake(r, equipment))
  if (!cakes.length) return null
  const pantryIds = new Set(pantry.map((p) => p.ingredient_id).filter(Boolean) as string[])
  const h = { ...history, pastCakeIds: menu.cake_recipe_id ? [menu.cake_recipe_id, ...history.pastCakeIds] : history.pastCakeIds }
  const unpinned = cakes.map((c) => ({ ...c, pinned: false }))
  return pickCake(unpinned, h, pantryIds, ingredients, Math.random, menu.cake_recipe_id)?.id ?? menu.cake_recipe_id
}
