import { describe, expect, it } from 'vitest'
import { emptyWeek, menuBudget, planMenu, type Menu, type MenuHistory } from '../src/lib/menu'
import { buildShoppingList, STAPLES_AISLE } from '../src/lib/shopping'
import { analyzeMenu } from '../src/lib/planner/report'
import { historyFrom } from '../src/lib/store'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false,
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]
const byId = new Map(base.map((r) => [r.id, r]))
function seeded(s = 1) { return () => { s = (s * 16807) % 2147483647; return s / 2147483647 } }
const noHistory: MenuHistory = { recentRecipeIds: new Set(), pastCakeIds: [] }
const opts = (n: number) => ({ budgetTarget: 100, budgetCap: 130, coefficient: 1, random: seeded(n) })
const fresh = (n = 1): Menu => planMenu(
  { week_start: '2026-12-14', cake_recipe_id: null, no_cake: true, cake_servings: null, status: 'brouillon', days: emptyWeek('2026-12-14') },
  base, ings, [], noHistory, opts(n), 'hiver').menu
const skip = (m: Menu, i: number): Menu => ({ ...m, days: m.days.map((d, k) => (k === i ? { ...d, skipped: true } : d)) })

/** Quantité totale à acheter par ingrédient (hors produits de base). */
const toBuy = (m: Menu) => new Map(buildShoppingList(m, byId, ings, []).filter((i) => i.aisle !== STAPLES_AISLE && i.ingredient_id).map((i) => [i.ingredient_id!, i.quantity ?? 0]))

describe('repas sauté (on mange dehors)', () => {
  it('sort le plat de la liste de courses et du budget', () => {
    const m = fresh()
    const skipped = skip(m, 2)
    const r = byId.get(m.days[2].recipe_id!)!
    // Ingrédients propres au plat sauté (absents des autres jours) : plus rien à acheter
    const others = new Set(m.days.filter((_, k) => k !== 2).flatMap((d) => byId.get(d.recipe_id!)!.ingredients.map((x) => x.ingredient_id)))
    const own = r.ingredients.map((x) => x.ingredient_id!).filter((id) => id && !others.has(id) && !ings.get(id)?.is_staple)
    expect(own.length).toBeGreaterThan(0)
    const after = toBuy(skipped)
    for (const id of own) expect(after.has(id)).toBe(false)
    // Et le menu sans ce jour coûte autant que si le jour était vide
    const empty: Menu = { ...m, days: m.days.map((d, k) => (k === 2 ? { ...d, recipe_id: null } : d)) }
    expect(menuBudget(skipped, byId, ings, []).budget.total).toBeCloseTo(menuBudget(empty, byId, ings, []).budget.total, 6)
    expect(menuBudget(skipped, byId, ings, []).budget.total).toBeLessThan(menuBudget(m, byId, ings, []).budget.total)
  })

  it('ne laisse pas de restes pour le lendemain midi', () => {
    const m = skip(fresh(2), 3)
    const report = analyzeMenu(m, byId, ings)
    expect(report.days[3].dinner).toBeNull()
    expect(report.days[4].lunch).toBeNull()
    expect(report.days[4].dinner).not.toBeNull()
  })

  it('garde le plat mis de côté et le jour vide quand on régénère', () => {
    for (const n of [3, 4, 5]) {
      const m = skip(fresh(n), 5)
      const kept = m.days[5].recipe_id
      const again = planMenu(m, base, ings, [], noHistory, opts(n + 10), 'hiver').menu
      expect(again.days[5].skipped).toBe(true)
      expect(again.days[5].recipe_id).toBe(kept)
      for (const [k, d] of again.days.entries()) if (k !== 5) expect(d.recipe_id).not.toBeNull()
      // « Autre » sur le jour sauté ne change rien
      expect(planMenu(m, base, ings, [], noHistory, opts(n), 'hiver', 5).menu.days[5].recipe_id).toBe(kept)
    }
  })

  it("annuler remet le plat d'origine", () => {
    const m = fresh(6)
    const back = { ...skip(m, 1), days: skip(m, 1).days.map((d) => ({ ...d, skipped: false })) }
    expect(buildShoppingList(back, byId, ings, [])).toEqual(buildShoppingList(m, byId, ings, []))
  })

  it("ne compte pas un repas sauté dans l'historique", () => {
    const prev = skip(fresh(7), 6)
    const prevWeek = { ...prev, week_start: '2026-12-07', days: prev.days.map((d, i) => ({ ...d, day: `2026-12-${String(7 + i).padStart(2, '0')}` })) }
    const h = historyFrom([prevWeek], '2026-12-14')
    expect(h.recentRecipeIds.has(prevWeek.days[6].recipe_id!)).toBe(false)
    expect(h.recentRecipeIds.has(prevWeek.days[0].recipe_id!)).toBe(true)
  })
})
