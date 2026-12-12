import { describe, expect, it } from 'vitest'
import { canMake, detectEquipment } from '../src/lib/meta'
import { emptyWeek, generateMenu, nextCake } from '../src/lib/menu'
import { suggest } from '../src/components/ProductInput'
import { FAMILIES } from '../src/lib/meta'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const base: Recipe[] = seed.recipes.map((r) => ({
  ...r, id: r.slug, kind: 'recette', servings: 4, liked: false, disliked: false, pinned: false, hidden: false, archived: false,
  ingredients: r.ingredients.map((x, position) => ({ ...x, position, name: null })),
})) as unknown as Recipe[]
function seeded(s = 1) { return () => { s = (s * 16807) % 2147483647; return s / 2147483647 } }

describe('équipement', () => {
  it('repère les appareils dans les étapes', () => {
    expect(detectEquipment(['Préchauffer le four à 180 °C.', 'Mixer la soupe.'])).toEqual(['four', 'mixeur'])
    expect(detectEquipment(['Prendre une fourchette.'])).toEqual([])
    expect(detectEquipment(['Monter les blancs en neige.'])).toEqual(['batteur'])
  })
  it('les recettes de départ ont leur équipement', () => {
    expect(base.filter((r) => r.equipment.includes('four')).length).toBeGreaterThan(30)
    expect(base.find((r) => r.slug === 'tartiflette')!.equipment).toContain('four')
  })
  it('null = tout est permis', () => {
    expect(canMake({ equipment: ['four'] }, null)).toBe(true)
    expect(canMake({ equipment: ['four'] }, ['mixeur'])).toBe(false)
    expect(canMake({ equipment: [] }, [])).toBe(true)
  })
  it('le menu ne propose que ce qui est faisable', () => {
    const week = { week_start: '2026-12-14', cake_recipe_id: null, no_cake: false, cake_servings: null, status: 'brouillon' as const, days: emptyWeek('2026-12-14') }
    const cakes = [
      { ...base[0], id: 'g-four', kind: 'gateau', equipment: ['four'] },
      { ...base[0], id: 'g-gaufre', kind: 'gateau', equipment: ['gaufrier'] },
    ] as Recipe[]
    for (let n = 1; n <= 5; n++) {
      const m = generateMenu(week, [...base, ...cakes], ings, [], { recentRecipeIds: new Set(), pastCakeIds: [] },
        { budgetTarget: 100, budgetCap: 120, coefficient: 1, equipment: ['gaufrier'], random: seeded(n) }, 'hiver')
      for (const d of m.days) expect(base.find((r) => r.id === d.recipe_id)!.equipment).not.toContain('four')
      expect(m.cake_recipe_id).toBe('g-gaufre')
    }
    expect(nextCake({ ...week, cake_recipe_id: null }, [...base, ...cakes], ings, [], { recentRecipeIds: new Set(), pastCakeIds: [] }, ['four'])).toBe('g-four')
  })
})

describe('suggestions de saisie', () => {
  const fam = Object.entries(FAMILIES).map(([k, v]) => ({ value: k, label: v.label }))
  it('propose les familles qui commencent par ce qu’on tape', () => {
    expect(suggest('cu', fam).map((s) => s.value)).toEqual(expect.arrayContaining(['curry']))
    expect(suggest('riz', fam).map((s) => s.value)).toEqual(expect.arrayContaining(['riz-saute', 'riz-plat']))
    expect(suggest('', fam).length).toBeGreaterThan(0)
  })
})
