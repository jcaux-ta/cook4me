import type { Ingredient, Recipe } from './types'
import { effectiveUnit, pieceGramsOf, scaleQuantity, toBaseAmount } from './quantities'
import { menuPortions, weekCost, type Menu, type PantryItem } from './menu'
import { NO_SCALE, type PortionScale } from './portions'

// ---------------------------------------------------------------------------
// Liste de courses : tirée du menu (invités compris), au paquet entier, frigo déduit
// ---------------------------------------------------------------------------

export interface ShoppingItem {
  id?: string
  menu_id?: string | null
  ingredient_id: string | null
  name: string | null
  /** besoin à acheter (unité de base), null si inconnu */
  quantity: number | null
  unit: string | null
  packs: number | null
  aisle: string
  estimated_cost: number | null
  /** article ajouté à la main (petit-déj, extras) : hors budget */
  off_menu: boolean
  checked: boolean
}

/** Ordre de passage dans le magasin. */
export const AISLE_ORDER = [
  'Fruits et légumes', 'Boucherie et volaille', 'Poissonnerie', 'Crèmerie et fromages',
  'Épicerie salée', 'Conserves et bocaux', 'Épicerie sucrée', 'Épices et condiments', 'Boissons', 'Surgelés',
]
export const STAPLES_AISLE = 'À vérifier dans le placard'
export const OTHER_AISLE = 'Divers'

export function aisleRank(aisle: string): number {
  if (aisle === STAPLES_AISLE) return 100
  if (aisle === OTHER_AISLE) return 90
  const i = AISLE_ORDER.indexOf(aisle)
  return i === -1 ? 80 : i
}

/** Clé qui identifie un article d'une liste à l'autre. */
export const itemKey = (i: Pick<ShoppingItem, 'ingredient_id' | 'name' | 'off_menu'>) =>
  (i.off_menu ? 'hors:' : '') + (i.ingredient_id ?? `libre:${(i.name ?? '').trim().toLowerCase()}`)

export function buildShoppingList(
  menu: Menu, recipes: Map<string, Recipe>, ingredients: Map<string, Ingredient>, pantry: PantryItem[], coefficient = 1, scale: PortionScale = NO_SCALE,
): ShoppingItem[] {
  const portions = menuPortions(menu, recipes, true, scale)
  const cost = weekCost(portions, ingredients, pantry, coefficient)
  const items: ShoppingItem[] = []
  for (const l of cost.lines) {
    if (l.toBuy <= 0) continue
    items.push({
      ingredient_id: l.ingredient.id, name: null, quantity: round(l.toBuy), unit: l.ingredient.unit, packs: l.packs,
      aisle: l.ingredient.aisle, estimated_cost: round2(l.cost), off_menu: false, checked: false,
    })
  }
  // Produits de base (huile, sel, épices…) et ingrédients hors catalogue : à vérifier, sans prix
  const staples = new Map<string, number>()
  const free = new Set<string>()
  for (const { recipe, servings } of portions) {
    const ratio = servings / (recipe.servings || 4)
    for (const ri of recipe.ingredients) {
      const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
      if (!ing) {
        if (ri.name?.trim()) free.add(ri.name.trim())
        continue
      }
      if (!ing.is_staple) continue
      const unit = effectiveUnit(ri, ing)
      staples.set(ing.id, (staples.get(ing.id) ?? 0) + toBaseAmount(scaleQuantity(ri.quantity, unit, ratio, ing.is_seasoning, pieceGramsOf(ing)), unit, ing))
    }
  }
  for (const [id, q] of staples) {
    const ing = ingredients.get(id)!
    items.push({ ingredient_id: id, name: null, quantity: q > 0 ? round(q) : null, unit: ing.unit, packs: null, aisle: STAPLES_AISLE, estimated_cost: 0, off_menu: false, checked: false })
  }
  const seen = new Set<string>()
  for (const n of free) {
    const k = n.toLowerCase()
    if (seen.has(k)) continue
    seen.add(k)
    items.push({ ingredient_id: null, name: n.charAt(0).toUpperCase() + n.slice(1), quantity: null, unit: null, packs: null, aisle: OTHER_AISLE, estimated_cost: null, off_menu: false, checked: false })
  }
  return sortItems(items, ingredients)
}

export function sortItems(items: ShoppingItem[], ingredients: Map<string, Ingredient>): ShoppingItem[] {
  const name = (i: ShoppingItem) => (i.ingredient_id ? ingredients.get(i.ingredient_id)?.name : null) ?? i.name ?? ''
  return [...items].sort((a, b) => aisleRank(a.aisle) - aisleRank(b.aisle) || a.aisle.localeCompare(b.aisle, 'fr') || name(a).localeCompare(name(b), 'fr'))
}

/**
 * Remet la liste à jour après un changement de menu : les articles du menu sont recalculés,
 * les cases déjà cochées restent cochées, les articles ajoutés à la main sont gardés.
 */
export function mergeShoppingList(current: ShoppingItem[], fresh: ShoppingItem[]): ShoppingItem[] {
  const old = new Map(current.filter((i) => !i.off_menu).map((i) => [itemKey(i), i]))
  const merged = fresh.map((f) => {
    const o = old.get(itemKey(f))
    return o ? { ...f, id: o.id, checked: o.checked } : f
  })
  return [...merged, ...current.filter((i) => i.off_menu)]
}

/** La liste enregistrée correspond-elle encore au menu ? */
export function listIsStale(current: ShoppingItem[], fresh: ShoppingItem[]): boolean {
  const a = current.filter((i) => !i.off_menu)
  if (a.length !== fresh.length) return true
  const m = new Map(a.map((i) => [itemKey(i), i]))
  return fresh.some((f) => {
    const o = m.get(itemKey(f))
    return !o || o.packs !== f.packs || Math.abs((o.quantity ?? 0) - (f.quantity ?? 0)) > 0.5
  })
}

// ---------------------------------------------------------------------------
// Après les courses : ticket, coefficient de prix, frigo
// ---------------------------------------------------------------------------

/** Articles réellement achetés : ceux cochés, ou toute la liste si rien n'est coché. */
export function boughtItems(items: ShoppingItem[]): ShoppingItem[] {
  const menuItems = items.filter((i) => !i.off_menu && i.aisle !== STAPLES_AISLE && i.ingredient_id)
  const checked = menuItems.filter((i) => i.checked)
  return checked.length ? checked : menuItems
}

/** Estimation des achats sans le coefficient (prix du catalogue), pour comparer au ticket. */
export function rawEstimate(items: ShoppingItem[], coefficient: number): number {
  const sum = boughtItems(items).reduce((s, i) => s + (i.estimated_cost ?? 0), 0)
  return coefficient > 0 ? sum / coefficient : sum
}

/**
 * Nouveau coefficient de prix : moyenne des derniers rapports ticket / estimation (4 au plus),
 * bornée entre 0,7 et 1,5 pour qu'un ticket bizarre ne dérègle pas tout.
 */
export function newCoefficient(receipts: { estimated: number; actual: number }[]): number {
  const ratios = receipts.filter((r) => r.estimated > 0 && r.actual > 0).slice(0, 4).map((r) => r.actual / r.estimated)
  if (!ratios.length) return 1
  const avg = ratios.reduce((s, r) => s + r, 0) / ratios.length
  return Math.round(Math.min(1.5, Math.max(0.7, avg)) * 100) / 100
}

export function locationForAisle(aisle: string): PantryItem['location'] {
  if (aisle === 'Surgelés') return 'congelateur'
  if (['Épicerie salée', 'Épicerie sucrée', 'Conserves et bocaux', 'Épices et condiments', 'Boissons'].includes(aisle)) return 'placard'
  return 'frigo'
}

export interface PantryUpdate {
  /** quantités du frigo utilisées par le menu, à retirer */
  consume: { ingredient_id: string; quantity: number }[]
  /** restes de paquets à ranger */
  leftovers: { ingredient_id: string; quantity: number; unit: string; location: PantryItem['location'] }[]
}

export function pantryUpdate(
  menu: Menu, items: ShoppingItem[], recipes: Map<string, Recipe>, ingredients: Map<string, Ingredient>, pantry: PantryItem[], scale: PortionScale = NO_SCALE,
): PantryUpdate {
  const cost = weekCost(menuPortions(menu, recipes, true, scale), ingredients, pantry)
  const consume = cost.lines.filter((l) => l.fromPantry > 0).map((l) => ({ ingredient_id: l.ingredient.id, quantity: l.fromPantry }))
  const leftovers: PantryUpdate['leftovers'] = []
  for (const i of boughtItems(items)) {
    const ing = ingredients.get(i.ingredient_id!)
    if (!ing?.pack_size || !i.packs || i.quantity === null) continue
    const rest = round(i.packs * ing.pack_size - i.quantity)
    // On ne garde pas les miettes (moins de 10 % du paquet)
    if (rest <= 0 || rest < ing.pack_size * 0.1) continue
    leftovers.push({ ingredient_id: ing.id, quantity: rest, unit: ing.unit, location: locationForAisle(ing.aisle) })
  }
  return { consume, leftovers }
}

/** Applique une mise à jour au frigo : renvoie les lignes à enregistrer et celles à supprimer. */
export function applyPantryUpdate(pantry: PantryItem[], u: PantryUpdate): { save: (Omit<PantryItem, 'id'> & { id?: string })[]; remove: string[] } {
  const save: (Omit<PantryItem, 'id'> & { id?: string })[] = []
  const remove: string[] = []
  for (const c of u.consume) {
    let left = c.quantity
    for (const p of pantry.filter((x) => x.ingredient_id === c.ingredient_id && (x.quantity ?? 0) > 0)) {
      if (left <= 0) break
      const take = Math.min(left, p.quantity!)
      left -= take
      const q = round(p.quantity! - take)
      if (q <= 0) remove.push(p.id)
      else save.push({ ...p, quantity: q })
    }
  }
  for (const l of u.leftovers) {
    const existing = pantry.find((p) => p.ingredient_id === l.ingredient_id && p.location === l.location && !remove.includes(p.id))
    const pending = existing && save.find((s) => s.id === existing.id)
    if (pending) pending.quantity = round((pending.quantity ?? 0) + l.quantity)
    else if (existing) save.push({ ...existing, quantity: round((existing.quantity ?? 0) + l.quantity) })
    else save.push({ ingredient_id: l.ingredient_id, name: null, quantity: l.quantity, unit: l.unit, location: l.location, origin: 'reste_paquet', expires_on: null })
  }
  return { save, remove }
}

const round = (n: number) => Math.round(n * 10) / 10
const round2 = (n: number) => Math.round(n * 100) / 100
