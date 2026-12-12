import { describe, expect, it } from 'vitest'
import { emptyWeek, generateMenu, menuBudget, type Menu, type PantryItem } from '../src/lib/menu'
import {
  STAPLES_AISLE, aisleRank, applyPantryUpdate, boughtItems, buildShoppingList, listIsStale, locationForAisle,
  mergeShoppingList, newCoefficient, pantryUpdate, rawEstimate,
} from '../src/lib/shopping'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false,
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]
const byId = new Map(base.map((r) => [r.id, r]))
function seeded(s = 1) { return () => { s = (s * 16807) % 2147483647; return s / 2147483647 } }
const menu = (n = 1): Menu => generateMenu(
  { week_start: '2026-12-14', cake_recipe_id: null, no_cake: true, cake_servings: null, status: 'brouillon', days: emptyWeek('2026-12-14') },
  base, ings, [], { recentRecipeIds: new Set(), pastCakeIds: [] }, { budgetTarget: 100, budgetCap: 120, coefficient: 1, random: seeded(n) }, 'hiver')

describe('liste de courses', () => {
  it('reprend le coût du menu, par rayon, produits de base à part', () => {
    const m = menu()
    const list = buildShoppingList(m, byId, ings, [])
    const b = menuBudget(m, byId, ings, [])
    const sum = list.reduce((s, i) => s + (i.estimated_cost ?? 0), 0)
    expect(sum).toBeCloseTo(b.real.main, 0)
    const ranks = list.map((i) => aisleRank(i.aisle))
    expect([...ranks].sort((a, c) => a - c)).toEqual(ranks)
    for (const i of list.filter((x) => x.aisle === STAPLES_AISLE)) expect(ings.get(i.ingredient_id!)!.is_staple).toBe(true)
    for (const i of list.filter((x) => x.aisle !== STAPLES_AISLE)) expect(ings.get(i.ingredient_id!)!.is_staple).toBe(false)
  })

  it('ne remet pas ce qui est déjà dans le frigo', () => {
    const m = menu()
    const list = buildShoppingList(m, byId, ings, [])
    const first = list.find((i) => i.aisle !== STAPLES_AISLE)!
    const pantry: PantryItem[] = [{ id: 'p1', ingredient_id: first.ingredient_id, name: null, quantity: 100000, unit: null, location: 'frigo', origin: 'manuel', expires_on: null }]
    const again = buildShoppingList(m, byId, ings, pantry)
    expect(again.find((i) => i.ingredient_id === first.ingredient_id && i.aisle !== STAPLES_AISLE)).toBeUndefined()
  })

  it('garde les cases cochées et le hors menu quand le menu change', () => {
    const a = buildShoppingList(menu(1), byId, ings, []).map((i, k) => ({ ...i, id: `x${k}`, checked: k === 0 }))
    const current = [...a, { ...a[1], id: 'h', ingredient_id: null, name: 'Café', off_menu: true, aisle: 'Divers' }]
    const b = buildShoppingList(menu(2), byId, ings, [])
    expect(listIsStale(current, a.map(({ id: _i, checked: _c, ...r }) => ({ ...r, checked: false })))).toBe(false)
    expect(listIsStale(current, b)).toBe(true)
    const merged = mergeShoppingList(current, b)
    expect(merged.find((i) => i.name === 'Café')).toBeTruthy()
    const kept = merged.find((i) => i.ingredient_id === a[0].ingredient_id && !i.off_menu && i.aisle === a[0].aisle)
    if (kept) expect(kept.checked).toBe(true)
  })
})

describe('après les courses', () => {
  it('compte seulement ce qui est coché, ou tout si rien ne l’est', () => {
    const list = buildShoppingList(menu(), byId, ings, [])
    expect(boughtItems(list).length).toBe(list.filter((i) => i.aisle !== STAPLES_AISLE).length)
    const one = list.map((i, k) => ({ ...i, checked: k === 0 }))
    expect(boughtItems(one).length).toBe(1)
    expect(rawEstimate(one, 1.25)).toBeCloseTo((one[0].estimated_cost ?? 0) / 1.25, 5)
  })

  it('calcule le coefficient de prix à partir des tickets', () => {
    expect(newCoefficient([])).toBe(1)
    expect(newCoefficient([{ estimated: 100, actual: 110 }, { estimated: 100, actual: 106 }])).toBe(1.08)
    expect(newCoefficient([{ estimated: 100, actual: 300 }])).toBe(1.5)
    expect(newCoefficient([1, 1, 1, 1, 2].map((k) => ({ estimated: 100, actual: 100 * k })))).toBe(1)
  })

  it('range les restes de paquets et retire ce qui a été pris dans le frigo', () => {
    const m = menu()
    const pick = buildShoppingList(m, byId, ings, []).find((i) => i.aisle !== STAPLES_AISLE)!
    const pantry: PantryItem[] = [{ id: 'p1', ingredient_id: pick.ingredient_id, name: null, quantity: 1, unit: null, location: 'frigo', origin: 'manuel', expires_on: null }]
    const list = buildShoppingList(m, byId, ings, pantry)
    const u = pantryUpdate(m, list, byId, ings, pantry)
    expect(u.consume).toEqual([{ ingredient_id: pick.ingredient_id, quantity: 1 }])
    for (const l of u.leftovers) {
      const ing = ings.get(l.ingredient_id)!
      expect(l.quantity).toBeGreaterThan(0)
      expect(l.quantity).toBeLessThan(ing.pack_size!)
      expect(l.location).toBe(locationForAisle(ing.aisle))
    }
    const { save, remove } = applyPantryUpdate(pantry, u)
    const p1 = save.find((s) => s.id === 'p1')
    if (p1) expect(p1.quantity).toBeGreaterThan(0) // complété par un reste
    else expect(remove).toContain('p1')
    expect(save.filter((s) => !s.id).every((s) => s.origin === 'reste_paquet' && s.unit)).toBe(true)
  })
})

describe('achat au poids', () => {
  it('ne compte que le poids nécessaire, et les pièces à l’unité entières', async () => {
    const { weekCost } = await import('../src/lib/menu')
    const carotte = { ...ings.get('carotte')!, pack_size: null }
    const oignon = { ...ings.get('oignon')!, pack_size: null }
    const r = { ...base[0], servings: 4, ingredients: [
      { position: 0, ingredient_id: 'carotte', name: null, quantity: 300, unit: null, note: null },
      { position: 1, ingredient_id: 'oignon', name: null, quantity: 1.5, unit: null, note: null },
    ] } as Recipe
    const m = new Map([['carotte', carotte], ['oignon', oignon]])
    const c = weekCost([{ recipe: r, servings: 4 }], m, [])
    const l = (id: string) => c.lines.find((x) => x.ingredient.id === id)!
    expect(l('carotte').packs).toBeNull()
    expect(l('carotte').cost).toBeCloseTo(0.3 * carotte.price!, 5)
    expect(l('oignon').cost).toBeCloseTo(2 * oignon.price!, 5)
    // Pièce au poids : pas d'arrondi à la pièce entière
    const m2 = new Map([['carotte', carotte], ['oignon', { ...oignon, piece_weight: 150 }]])
    const c2 = weekCost([{ recipe: r, servings: 4 }], m2, [])
    expect(c2.lines.find((x) => x.ingredient.id === 'oignon')!.cost).toBeCloseTo(1.5 * oignon.price!, 5)
  })
})
