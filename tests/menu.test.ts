import { describe, expect, it } from 'vitest'
import { emptyWeek, generateMenu, menuBudget, mondayOf, refreshParts, servingsForGuests, weekCost, type Menu, type MenuHistory, type PantryItem } from '../src/lib/menu'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false,
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]

function seeded(seed = 1) { let s = seed; return () => { s = (s * 16807) % 2147483647; return s / 2147483647 } }
const noHistory: MenuHistory = { recentRecipeIds: new Set(), pastCakeIds: [] }
const opts = (n = 1) => ({ budgetTarget: 100, budgetCap: 120, coefficient: 1, random: seeded(n) })
const week = (): Menu => ({ week_start: '2026-12-14', cake_recipe_id: null, no_cake: false, cake_servings: null, status: 'brouillon', days: emptyWeek('2026-12-14') })
const byId = (rs: Recipe[]) => new Map(rs.map((r) => [r.id, r]))

describe('dates', () => {
  it('trouve le lundi', () => {
    expect(mondayOf(new Date(2026, 11, 12))).toBe('2026-12-07') // samedi 12/12
    expect(mondayOf(new Date(2026, 11, 14))).toBe('2026-12-14')
  })
  it('calcule les portions avec invités', () => {
    expect(servingsForGuests(4, true)).toBe(8)
    expect(servingsForGuests(4, false)).toBe(6)
  })
})

describe('parts du foyer', () => {
  it('régénérer la semaine reprend la taille du foyer réglée', () => {
    // menu fait quand une seule personne était réglée : 2 parts par jour
    const days = emptyWeek('2026-12-14', 1)
    days[2] = { ...days[2], locked: true }
    days[5] = { ...days[5], guests: 3, servings: servingsForGuests(3, true, 1) }
    const out = refreshParts(days, 2)
    expect(out.map((d) => d.servings)).toEqual([4, 4, 2, 4, 4, 7, 4]) // jour verrouillé inchangé, invités gardés
    expect(refreshParts(emptyWeek('2026-12-14', 2), 2).map((d) => d.servings)).toEqual([4, 4, 4, 4, 4, 4, 4])
  })

  it('« Autre » sur un jour garde les parts ajoutées à la main et remonte seulement celles qui manquent', () => {
    const days = emptyWeek('2026-12-14', 2)
    days[1] = { ...days[1], servings: 6 } // 2 parts en plus pour le congélateur
    days[3] = { ...days[3], servings: 2 } // menu d'avant le changement de foyer
    expect(refreshParts(days, 2, 1)[1].servings).toBe(6)
    expect(refreshParts(days, 2, 3)[3].servings).toBe(4)
    expect(refreshParts(days, 2, 3)[1].servings).toBe(6) // les autres jours ne bougent pas
  })
})

describe('générateur de menu', () => {
  for (const n of [1, 2, 3, 4, 5, 6, 7, 8]) {
    it(`respecte les règles (tirage ${n})`, () => {
      const m = generateMenu(week(), base, ings, [], noHistory, opts(n), 'hiver')
      const rs = m.days.map((d) => base.find((r) => r.id === d.recipe_id)!)
      expect(rs.every(Boolean)).toBe(true)
      expect(new Set(rs.map((r) => r.id)).size).toBe(7)
      for (let i = 1; i < 7; i++) expect(rs[i].family, `${rs[i - 1].title} / ${rs[i].title}`).not.toBe(rs[i - 1].family)
      const cats = rs.map((r) => r.category)
      for (const c of ['viande', 'poisson', 'vegetarien']) expect(cats.filter((x) => x === c).length).toBeGreaterThanOrEqual(1)
      const b = menuBudget(m, byId(base), ings, [], 1)
      expect(b.budget.total).toBeLessThanOrEqual(120)
    })
  }

  it('place les épinglées et ignore les masquées', () => {
    const rs = base.map((r) => r.slug === 'tartiflette' ? { ...r, pinned: true } : r.category === 'poisson' ? { ...r, hidden: true } : r)
    const m = generateMenu(week(), rs, ings, [], noHistory, opts(3), 'hiver')
    const ids = m.days.map((d) => d.recipe_id)
    expect(ids).toContain('tartiflette')
    expect(m.days.find((d) => d.recipe_id === 'tartiflette')!.locked).toBe(true)
    for (const id of ids) expect(rs.find((r) => r.id === id)!.category).not.toBe('poisson')
  })

  it('choisit rarement les recettes « bof »', () => {
    const disliked = new Set(base.filter((r) => r.category === 'vegetarien').slice(0, 20).map((r) => r.id))
    const rs = base.map((r) => (disliked.has(r.id) ? { ...r, disliked: true } : r))
    let hits = 0
    for (let n = 1; n <= 20; n++) hits += generateMenu(week(), rs, ings, [], noHistory, opts(n), 'hiver').days.filter((d) => disliked.has(d.recipe_id!)).length
    expect(hits / 20).toBeLessThan(0.5) // moins d'une par semaine en moyenne
  })

  it('ne reprend pas un plat des 4 dernières semaines', () => {
    const recent = new Set(base.slice(0, 60).map((r) => r.id))
    const m = generateMenu(week(), base, ings, [], { recentRecipeIds: recent, pastCakeIds: [] }, opts(2), 'hiver')
    for (const d of m.days) expect(recent.has(d.recipe_id!)).toBe(false)
  })

  it('privilégie le frigo', () => {
    const pantry: PantryItem[] = [{ id: 'p', ingredient_id: 'lait-coco', name: null, quantity: 400, unit: 'ml', location: 'placard', origin: 'manuel', expires_on: null },
      { id: 'q', ingredient_id: 'pois-chiches', name: null, quantity: 2, unit: 'piece', location: 'placard', origin: 'manuel', expires_on: null }]
    const uses = (m: Menu) => m.days.filter((d) => base.find((r) => r.id === d.recipe_id)!.ingredients.some((i) => i.ingredient_id === 'lait-coco' || i.ingredient_id === 'pois-chiches')).length
    let without = 0
    let withPantry = 0
    for (let n = 1; n <= 10; n++) {
      without += uses(generateMenu(week(), base, ings, [], noHistory, opts(n), 'hiver'))
      const u = uses(generateMenu(week(), base, ings, pantry, noHistory, opts(n), 'hiver'))
      expect(u, `tirage ${n}`).toBeGreaterThanOrEqual(1) // chaque semaine utilise ce qu'il y a au placard
      withPantry += u
    }
    expect(withPantry).toBeGreaterThanOrEqual(1.5 * without)
  })

  it('régénère un seul jour sans toucher aux autres', () => {
    const m = generateMenu(week(), base, ings, [], noHistory, opts(4), 'hiver')
    const m2 = generateMenu(m, base, ings, [], noHistory, opts(9), 'hiver', 2)
    m.days.forEach((d, i) => { if (i !== 2) expect(m2.days[i].recipe_id).toBe(d.recipe_id) })
    expect(m2.days[2].recipe_id).not.toBeNull()
  })

  it('remplace la recette la plus chère pour passer sous le plafond, jamais le gâteau', () => {
    const cake = { ...base[0], id: 'gateau-cher', slug: 'gateau-cher', kind: 'gateau', category: null, family: 'gateau', ingredients: [{ position: 0, ingredient_id: 'saumon', name: null, quantity: 2000, unit: null, note: null }] } as unknown as Recipe
    const rs = [...base, cake]
    const m = generateMenu(week(), rs, ings, [], noHistory, { ...opts(5), budgetCap: 110 }, 'hiver')
    expect(m.cake_recipe_id).toBe('gateau-cher')
    const b = menuBudget(m, byId(rs), ings, [], 1)
    expect(b.budget.total).toBeLessThanOrEqual(110 + 1e-6)
  })

  it('sans fiche gâteau, pas de gâteau', () => {
    expect(generateMenu(week(), base, ings, [], noHistory, opts(1), 'hiver').cake_recipe_id).toBeNull()
  })
})

describe('coût de la semaine', () => {
  const tartiflette = base.find((r) => r.slug === 'tartiflette')!
  it('arrondit au paquet entier et déduit le frigo', () => {
    const w = weekCost([{ recipe: tartiflette, servings: 4 }], ings, [], 1)
    const lardons = w.lines.find((l) => l.ingredient.id === 'lardons')!
    expect(lardons.packs).toBe(1)
    const pdt = w.lines.find((l) => l.ingredient.id === 'pomme-de-terre')!
    expect(pdt.packs).toBe(1) // 1,2 kg -> filet de 2,5 kg
    expect(pdt.leftover).toBe(1300)
    const w2 = weekCost([{ recipe: tartiflette, servings: 4 }], ings, [{ id: 'x', ingredient_id: 'pomme-de-terre', name: null, quantity: 2000, unit: 'g', location: 'placard', origin: 'manuel', expires_on: null }], 1)
    expect(w2.lines.find((l) => l.ingredient.id === 'pomme-de-terre')!.cost).toBe(0)
    expect(w2.total).toBeLessThan(w.total)
  })
  it("n'ajoute pas une boîte de conserve pour un petit dépassement", () => {
    const chili = base.find((r) => r.slug === 'chili-de-haricots-noirs-et-patate-douce')!
    const beans = (servings: number) => weekCost([{ recipe: chili, servings }], ings, [], 1).lines.find((l) => l.ingredient.id === 'haricots-noirs')!
    expect(beans(4).packs).toBe(2)
    expect(beans(4.6).packs).toBe(2) // parts un peu plus grosses : 2,25 boîtes -> 2, pas 3
    expect(beans(5).packs).toBe(3) // 2,5 boîtes : il en faut bien 3
    expect(beans(1).packs).toBe(1)
  })
  it('met le surplus des invités à part', () => {
    const m = week()
    m.days = m.days.map((d, i) => ({ ...d, recipe_id: base[i * 3].id }))
    m.days[5] = { ...m.days[5], guests: 4, servings: servingsForGuests(4, true) }
    const b = menuBudget(m, byId(base), ings, [], 1)
    expect(b.guestsExtra).toBeGreaterThan(0)
    expect(b.guestsByDay).toHaveLength(1)
    expect(b.real.total).toBeGreaterThan(b.budget.total)
  })
})
