import { describe, expect, it } from 'vitest'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'
import {
  emptyWeek, menuBudget, planMenu, scaleFor, servingsForGuests, type GenerateOptions, type Menu, type MenuHistory,
} from '../src/lib/menu'
import { analyzeMenu } from '../src/lib/planner/report'
import { recipeFeatures } from '../src/lib/planner/features'
import { mixTargets } from '../src/lib/planner/objective'
import { recipeAvoidedBy } from '../src/lib/avoid'
import { householdNeeds, type Person } from '../src/lib/needs'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false, updated_at: 'x',
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]
const byId = new Map(base.map((r) => [r.id, r]))
function seeded(s = 1) { return () => { s = (s * 16807) % 2147483647; return s / 2147483647 } }
const noHistory: MenuHistory = { recentRecipeIds: new Set(), pastCakeIds: [] }
const week = (household = 2, ws = '2026-12-14'): Menu => ({ week_start: ws, cake_recipe_id: null, no_cake: true, cake_servings: null, status: 'brouillon', days: emptyWeek(ws, household) })
const people: Person[] = [{ name: 'Alex', kcal: 2500 }, { name: 'Sam', kcal: 1900 }]
const opts = (n: number, extra: Partial<GenerateOptions> = {}): GenerateOptions => ({ budgetTarget: 90, budgetCap: 110, coefficient: 1, people, random: seeded(n), ...extra })
const recipesOf = (m: Menu) => m.days.map((d) => byId.get(d.recipe_id!)!)
const needsStd = householdNeeds([])

describe('algorithme v2 : règles', () => {
  for (const n of [1, 2, 3]) {
    it(`semaine complète, sans doublon ni enchaînement de familles (tirage ${n})`, () => {
      const { menu } = planMenu(week(), base, ings, [], noHistory, opts(n), 'hiver')
      const rs = recipesOf(menu)
      expect(rs.every(Boolean)).toBe(true)
      expect(new Set(rs.map((r) => r.id)).size).toBe(7)
      for (let i = 1; i < 7; i++) expect(rs[i].family, `${rs[i - 1].title} / ${rs[i].title}`).not.toBe(rs[i - 1].family)
      // tous les plats se gardent jusqu'au lendemain midi
      for (const r of rs) expect(r.lunchbox || r.reheats, r.title).toBe(true)
    })
  }

  it('ne propose jamais un aliment évité', () => {
    const cases: string[][] = [
      ['groupe:poisson', 'groupe:fruits-de-mer'],
      ['groupe:viande', 'groupe:poisson', 'groupe:fruits-de-mer'],
      ['groupe:porc', 'groupe:gluten'],
      ['coriandre', 'champignon', 'groupe:fromage'],
    ]
    for (const avoided of cases) {
      for (const n of [1, 2]) {
        const { menu } = planMenu(week(), base, ings, [], noHistory, opts(n, { avoided }), 'hiver')
        for (const r of recipesOf(menu)) expect(recipeAvoidedBy(r, avoided, ings), `${avoided.join(', ')} : ${r.title}`).toEqual([])
      }
    }
  })

  it('écarte une recette épinglée qui contient un aliment évité, et dit pourquoi', () => {
    const rs = base.map((r) => (r.slug === 'tartiflette' ? { ...r, pinned: true } : r))
    const { menu, plan } = planMenu(week(), rs, ings, [], noHistory, opts(1, { avoided: ['groupe:porc'] }), 'hiver')
    expect(menu.days.map((d) => d.recipe_id)).not.toContain('tartiflette')
    expect(plan.rejectedPins.map((x) => x.recipe.id)).toEqual(['tartiflette'])
    expect(plan.rejectedPins[0].reason).toMatch(/aliment évité/)
  })

  it('garde les jours verrouillés et place les épinglées', () => {
    const first = planMenu(week(), base, ings, [], noHistory, opts(4), 'hiver').menu
    const locked = { ...first, days: first.days.map((d, i) => (i === 3 ? { ...d, locked: true } : d)) }
    const rs = base.map((r) => (r.slug === 'tartiflette' ? { ...r, pinned: true } : r))
    const { menu } = planMenu(locked, rs, ings, [], noHistory, opts(5), 'hiver')
    expect(menu.days[3].recipe_id).toBe(first.days[3].recipe_id)
    const t = menu.days.find((d) => d.recipe_id === 'tartiflette')
    expect(t?.locked).toBe(true)
  })

  it('respecte le plafond du budget au centime près (portions ajustées comprises)', () => {
    for (const [n, cap] of [[1, 110], [2, 80], [3, 70]] as const) {
      const o = opts(n, { budgetTarget: cap - 10, budgetCap: cap })
      const { menu } = planMenu(week(), base, ings, [], noHistory, o, 'hiver')
      const b = menuBudget(menu, byId, ings, [], 1, scaleFor(o, ings))
      expect(b.budget.total, `plafond ${cap}`).toBeLessThanOrEqual(cap + 1e-6)
    }
  })

  it('respecte le plafond même quand il empêche de tenir les repères', () => {
    // Plafond trop bas pour deux poissons par semaine : le plafond passe avant l'équilibre
    for (const n of [1, 8]) {
      const o = opts(n, { people: [{ name: 'A', kcal: 2200 }, { name: 'B', kcal: 2000 }], budgetTarget: 55, budgetCap: 65 })
      const { menu } = planMenu(week(), base, ings, [], noHistory, o, 'hiver')
      expect(menuBudget(menu, byId, ings, [], 1, scaleFor(o, ings)).budget.total, `tirage ${n}`).toBeLessThanOrEqual(65 + 1e-6)
    }
  })

  it('respecte le temps réglé du lundi au vendredi', () => {
    for (const n of [1, 2]) {
      const { menu } = planMenu(week(), base, ings, [], noHistory, opts(n, { weekdayMaxMinutes: 30 }), 'hiver')
      for (const r of recipesOf(menu).slice(0, 5)) expect((r.prep_min ?? 0) + (r.cook_min ?? 0), r.title).toBeLessThanOrEqual(30)
    }
  })

  it('ne reprend pas un plat des semaines précédentes et tient compte du dimanche d’avant', () => {
    const last = planMenu(week(2, '2026-12-07'), base, ings, [], noHistory, opts(7), 'hiver').menu
    const ids = new Set(last.days.map((d) => d.recipe_id!))
    const h: MenuHistory = {
      recentRecipeIds: ids, pastCakeIds: [], weeksAgo: new Map([...ids].map((id) => [id, 1])), previousSunday: last.days[6],
    }
    const { menu } = planMenu(week(), base, ings, [], h, opts(8), 'hiver')
    for (const d of menu.days) expect(ids.has(d.recipe_id!)).toBe(false)
    // lundi midi = restes du dimanche : pas deux plats de la même famille à la suite
    expect(byId.get(menu.days[0].recipe_id!)!.family).not.toBe(byId.get(last.days[6].recipe_id!)!.family)
  })

  it('régénère un seul jour : les autres ne bougent pas et le plat change', () => {
    const m = planMenu(week(), base, ings, [], noHistory, opts(4), 'hiver').menu
    const m2 = planMenu(m, base, ings, [], noHistory, opts(9), 'hiver', 2).menu
    m.days.forEach((d, i) => { if (i !== 2) expect(m2.days[i].recipe_id).toBe(d.recipe_id) })
    expect(m2.days[2].recipe_id).not.toBe(m.days[2].recipe_id)
  })

  it('donne le même menu pour le même tirage', () => {
    const a = planMenu(week(), base, ings, [], noHistory, opts(11), 'hiver').menu
    const b = planMenu(week(), base, ings, [], noHistory, opts(11), 'hiver').menu
    expect(a.days.map((d) => d.recipe_id)).toEqual(b.days.map((d) => d.recipe_id))
  })

  it('compose une semaine en moins d’une seconde', () => {
    const t = performance.now()
    planMenu(week(), base, ings, [], noHistory, opts(12), 'hiver')
    expect(performance.now() - t).toBeLessThan(1000)
  })
})

describe('algorithme v2 : kcal de chacun', () => {
  it('chaque personne a ses kcal à ±3 % sur la semaine, ±6 % chaque jour', () => {
    for (const n of [1, 2, 3, 4]) {
      const o = opts(n)
      const { menu } = planMenu(week(), base, ings, [], noHistory, o, 'hiver')
      const report = analyzeMenu(menu, byId, ings, scaleFor(o, ings))
      expect(report.configured).toBe(true)
      for (const p of report.people) {
        expect(Math.abs(p.deviation!), `${p.name} (tirage ${n})`).toBeLessThanOrEqual(0.03)
        expect(p.worstDay!, `${p.name} (tirage ${n})`).toBeLessThanOrEqual(0.06)
      }
    }
  })

  it('suit des besoins très différents (sportif seul, famille de 4)', () => {
    const cases: Person[][] = [
      [{ name: 'Solo', kcal: 3200 }],
      [{ name: 'A', kcal: 2400 }, { name: 'B', kcal: 1900 }, { name: 'C', kcal: 1600 }, { name: 'D', kcal: 1400 }],
    ]
    for (const ps of cases) {
      const o = opts(3, { people: ps, budgetTarget: 150, budgetCap: 190 })
      const { menu } = planMenu(week(ps.length), base, ings, [], noHistory, o, 'hiver')
      expect(menu.days[0].servings).toBe(ps.length * 2)
      const report = analyzeMenu(menu, byId, ings, scaleFor(o, ings))
      for (const p of report.people) expect(Math.abs(p.deviation!), p.name).toBeLessThanOrEqual(0.03)
    }
  })

  it('compte les invités avec une part d’adulte moyen, hors budget', () => {
    const o = opts(2)
    const scale = scaleFor(o, ings)
    const m = planMenu(week(), base, ings, [], noHistory, o, 'hiver').menu
    const withGuests = { ...m, days: m.days.map((d, i) => (i === 5 ? { ...d, guests: 3, servings: servingsForGuests(3, true) } : d)) }
    const b = menuBudget(withGuests, byId, ings, [], 1, scale)
    expect(b.guestsByDay).toHaveLength(1)
    expect(b.real.total).toBeGreaterThan(b.budget.total)
    // le budget du foyer ne change pas
    expect(b.budget.total).toBeCloseTo(menuBudget(m, byId, ings, [], 1, scale).budget.total, 6)
  })
})

describe('algorithme v2 : équilibre et diversité', () => {
  const seeds = [1, 2, 3, 4, 5, 6]
  const reports = seeds.map((n) => {
    const o = opts(n)
    const { menu } = planMenu(week(), base, ings, [], noHistory, o, 'hiver')
    return { menu, report: analyzeMenu(menu, byId, ings, scaleFor(o, ings)) }
  })

  it('respecte les repères nutritionnels (ANSES, PNNS)', () => {
    for (const { report } of reports) {
      for (const c of report.checks) expect(c.status, `${c.label} : ${c.detail}`).not.toBe('warn')
      expect(report.pnns.fishMeals).toBeGreaterThanOrEqual(2)
      expect(report.pnns.fattyFishMeals).toBeGreaterThanOrEqual(1)
      expect(report.pnns.legumeMeals).toBeGreaterThanOrEqual(2)
      expect(report.pnns.redMeatCooked).toBeLessThanOrEqual(500)
      expect(report.pnns.charcuterie).toBeLessThanOrEqual(150)
    }
  })

  // Profils variés : le bilan doit rester entièrement au vert (sauf contraintes impossibles, voir plus bas)
  const two: Person[] = [{ name: 'A', kcal: 2200 }, { name: 'B', kcal: 2000 }]
  const profiles: [string, Partial<GenerateOptions>][] = [
    ['sans réglage', { people: [] }],
    ['sans poisson', { people: two, avoided: ['groupe:poisson', 'groupe:fruits-de-mer'] }],
    ['végétarien', { people: two, avoided: ['groupe:viande', 'groupe:poisson', 'groupe:fruits-de-mer'] }],
    ['sans porc ni gluten', { people: two, avoided: ['groupe:porc', 'groupe:gluten'] }],
    ['solo, 3 200 kcal', { people: [{ name: 'A', kcal: 3200 }] }],
    ['famille de 4', { people: [{ name: 'A', kcal: 2400 }, { name: 'B', kcal: 1900 }, { name: 'C', kcal: 1600 }, { name: 'D', kcal: 1400 }], budgetTarget: 150, budgetCap: 180 }],
    ['petits besoins', { people: [{ name: 'A', kcal: 1600 }, { name: 'B', kcal: 1500 }] }],
  ]
  for (const [name, extra] of profiles) {
    it(`garde tous les repères au vert : ${name}`, () => {
      for (const n of [1, 2]) {
        const o = opts(n, extra)
        const { menu } = planMenu(week(o.people?.length || 2), base, ings, [], noHistory, o, 'hiver')
        const report = analyzeMenu(menu, byId, ings, scaleFor(o, ings), { avoided: o.avoided })
        for (const c of report.checks) expect(c.status, `${name}, tirage ${n} : ${c.label} : ${c.detail}`).not.toBe('warn')
      }
    })
  }

  it('varie les aliments, les protéines, les féculents et les cuisines', () => {
    for (const { menu, report } of reports) {
      const d = report.diversity
      expect(d.plants.length).toBeGreaterThanOrEqual(18)
      expect(new Set(d.proteins).size).toBeGreaterThanOrEqual(6)
      expect(new Set(d.flavors).size).toBeGreaterThanOrEqual(4)
      const fs = recipesOf(menu).map((r) => recipeFeatures(r, ings, needsStd, 'hiver'))
      for (let i = 1; i < 7; i++) {
        if (fs[i].proteinClass) expect(fs[i].proteinClass, `${fs[i - 1].id} / ${fs[i].id}`).not.toBe(fs[i - 1].proteinClass)
        if (fs[i].starchClass !== 'aucun') expect(fs[i].starchClass, `${fs[i - 1].id} / ${fs[i].id}`).not.toBe(fs[i - 1].starchClass)
      }
    }
  })

  it('suit la répartition viande / poisson / végétarien réglée', () => {
    const { menu } = planMenu(week(), base, ings, [], noHistory, opts(2, { mix: { viande: 1, poisson: 2, vegetarien: 4 } }), 'hiver')
    const count = (c: string) => recipesOf(menu).filter((r) => r.category === c).length
    expect(count('vegetarien')).toBe(4)
    expect(count('viande')).toBe(1)
  })

  it('redonne la part d’une catégorie impossible aux autres', () => {
    const t = mixTargets({ viande: 3, poisson: 2, vegetarien: 2 }, { viande: 0, poisson: 10, vegetarien: 10 })
    expect(t[0]).toBe(0)
    expect(t[1] + t[2]).toBeCloseTo(7, 9)
    expect(t[1]).toBeCloseTo(3.5, 9)
  })

  it('change de plats d’une semaine à l’autre', () => {
    const past: string[][] = []
    const seen = new Set<string>()
    for (let w = 0; w < 6; w++) {
      const ws = `2027-01-${String(4 + 7 * w).padStart(2, '0')}`
      const weeksAgo = new Map<string, number>()
      for (let k = past.length - 1; k >= 0; k--) for (const id of past[k]) if (!weeksAgo.has(id)) weeksAgo.set(id, past.length - k)
      const recent = new Set([...weeksAgo].filter(([, a]) => a <= 4).map(([id]) => id))
      const h: MenuHistory = { recentRecipeIds: recent, pastCakeIds: [], weeksAgo }
      const { menu } = planMenu(week(2, ws), base, ings, [], h, opts(20 + w), 'hiver')
      const ids = menu.days.map((d) => d.recipe_id!)
      for (const id of ids) { expect(recent.has(id)).toBe(false); seen.add(id) }
      past.push(ids)
    }
    // Aucun plat des 4 dernières semaines ; pour tenir l'objectif de budget, un plat peut revenir après 5 semaines
    expect(seen.size).toBeGreaterThanOrEqual(39)
  })
})

describe('algorithme v2 : objectif de budget', () => {
  const costOf = (menu: Menu, o: GenerateOptions, recipes = byId) => menuBudget(menu, recipes, ings, [], 1, scaleFor(o, ings)).budget.total
  const warnings = (menu: Menu, o: GenerateOptions) => analyzeMenu(menu, byId, ings, scaleFor(o, ings)).checks.filter((c) => c.status === 'warn').map((c) => `${c.label} : ${c.detail}`)

  it('reste sous l’objectif quand un menu équilibré y tient', () => {
    for (const target of [100, 90]) {
      for (const n of [1, 2, 3, 4]) {
        const o = opts(n, { budgetTarget: target, budgetCap: target + 20 })
        const { menu } = planMenu(week(), base, ings, [], noHistory, o, 'hiver')
        expect(costOf(menu, o), `objectif ${target} €, tirage ${n}`).toBeLessThanOrEqual(target + 1e-6)
        expect(warnings(menu, o), `objectif ${target} €, tirage ${n}`).toEqual([])
      }
    }
  })

  it('garde l’équilibre quand l’objectif est trop serré, en le dépassant le moins possible', () => {
    for (const n of [1, 2, 3]) {
      const tight = opts(n, { budgetTarget: 60, budgetCap: 110 })
      const easy = opts(n, { budgetTarget: 100, budgetCap: 110 })
      const a = planMenu(week(), base, ings, [], noHistory, tight, 'hiver').menu
      const b = planMenu(week(), base, ings, [], noHistory, easy, 'hiver').menu
      expect(warnings(a, tight), `tirage ${n}`).toEqual([])
      expect(costOf(a, tight)).toBeLessThanOrEqual(110 + 1e-6)
      // au-dessus de 60 €, mais bien moins cher que le menu fait pour 100 €
      expect(costOf(a, tight), `tirage ${n}`).toBeLessThan(costOf(b, easy) - 10)
    }
  })

  it('ne ressert pas un plat « je n’aime pas » pour tenir le budget', () => {
    const o = opts(3, { budgetTarget: 80, budgetCap: 110 })
    const first = planMenu(week(), base, ings, [], noHistory, o, 'hiver').menu
    const cheap = new Set(first.days.map((d) => d.recipe_id!))
    const rs = base.map((r) => (cheap.has(r.id) ? { ...r, disliked: true } : r))
    const again = planMenu(week(), rs, ings, [], noHistory, opts(3, { budgetTarget: 80, budgetCap: 110 }), 'hiver').menu
    expect(again.days.filter((d) => cheap.has(d.recipe_id!))).toEqual([])
  })

  it('« Régénérer » propose d’autres plats, même avec un budget serré', () => {
    for (const n of [1, 2, 3]) {
      const o = opts(n, { budgetTarget: 80, budgetCap: 100 })
      const first = planMenu(week(), base, ings, [], noHistory, o, 'hiver').menu
      const again = planMenu(first, base, ings, [], noHistory, opts(n + 50, { budgetTarget: 80, budgetCap: 100 }), 'hiver').menu
      const kept = again.days.filter((d, i) => d.recipe_id === first.days[i].recipe_id || first.days.some((x) => x.recipe_id === d.recipe_id))
      expect(kept.length, `tirage ${n}`).toBeLessThanOrEqual(1)
    }
  })
})

describe('« Autre » sur un jour', () => {
  it('ne repropose pas un plat déjà vu et varie les protéines', () => {
    let { menu } = planMenu(week(), base, ings, [], noHistory, opts(4), 'hiver')
    const seen: string[] = [menu.days[2].recipe_id!]
    for (let k = 0; k < 12; k++) {
      menu = planMenu(menu, base, ings, [], noHistory, opts(10 + k, { proposed: seen }), 'hiver', 2).menu
      const id = menu.days[2].recipe_id!
      expect(seen, `${id} reproposé`).not.toContain(id)
      seen.push(id)
    }
    const proteins = new Set(seen.map((id) => recipeFeatures(byId.get(id)!, ings, needsStd, 'hiver').mainProtein))
    expect(proteins.size).toBeGreaterThanOrEqual(6)
  })

  it('quand tout a été vu, repart de zéro au lieu de rester bloqué', () => {
    const { menu } = planMenu(week(), base, ings, [], noHistory, opts(5), 'hiver')
    const all = base.map((r) => r.id)
    const next = planMenu(menu, base, ings, [], noHistory, opts(6, { proposed: all }), 'hiver', 3).menu
    expect(next.days[3].recipe_id).toBeTruthy()
    expect(next.days[3].recipe_id).not.toBe(menu.days[3].recipe_id)
  })
})
