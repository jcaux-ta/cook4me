import { describe, expect, it } from 'vitest'
import seed from '../src/seed/seed.json'
import type { Ingredient, Recipe } from '../src/lib/types'
import { visibleRecipes, withFlags } from '../src/lib/sharing'

const ings = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
const HOME = { id: 'foyer-a', edits_library: false }

const raw = (slug: string, household_id: string | null, ingredient_ids: string[], extra: Partial<Recipe> = {}): Recipe => ({
  id: slug, slug, kind: 'recette', title: slug, category: 'viande', family: null, starch: null, seasons: [], servings: 4,
  prep_min: null, cook_min: null, rest_min: null, lunchbox: true, reheats: true, vessel: null, equipment: [], mold_size: null,
  steps: [], notes: null, image_url: null, source: null, liked: false, disliked: false, pinned: false, hidden: false,
  archived: false, is_seed: household_id === null, household_id, owner: 'seed', editable: false, created_at: '', updated_at: '',
  ingredients: ingredient_ids.map((ingredient_id, position) => ({ position, ingredient_id, name: null, quantity: 1, unit: null, note: null })),
  ...extra,
})

describe('provenance et droits', () => {
  it('distingue recettes de départ, les nôtres et celles des autres foyers', () => {
    expect(withFlags(raw('a', null, []), undefined, HOME)).toMatchObject({ owner: 'seed', editable: false })
    expect(withFlags(raw('a', null, []), undefined, { id: 'foyer-a', edits_library: true })).toMatchObject({ owner: 'seed', editable: true })
    expect(withFlags(raw('b', 'foyer-a', []), undefined, HOME)).toMatchObject({ owner: 'mine', editable: true })
    expect(withFlags(raw('c', 'foyer-b', []), undefined, HOME)).toMatchObject({ owner: 'other', editable: false })
  })

  it("prend les likes et notes de notre foyer, jamais ceux stockés sur la fiche partagée", () => {
    const r = raw('c', 'foyer-b', [], { liked: true, notes: 'notes du foyer B' })
    expect(withFlags(r, undefined, HOME)).toMatchObject({ liked: false, notes: null })
    const flags = { recipe_id: 'c', liked: true, disliked: false, pinned: true, hidden: false, notes: 'à nous' }
    expect(withFlags(r, flags, HOME)).toMatchObject({ liked: true, pinned: true, notes: 'à nous' })
  })
})

describe('plats partagés et aliments évités', () => {
  const recipes = [
    withFlags(raw('seed-lardons', null, ['lardons', 'oignon']), undefined, HOME),
    withFlags(raw('nous-lardons', 'foyer-a', ['lardons']), undefined, HOME),
    withFlags(raw('autre-lardons', 'foyer-b', ['lardons', 'pates']), undefined, HOME),
    withFlags(raw('autre-coriandre', 'foyer-b', ['coriandre', 'riz']), undefined, HOME),
    withFlags(raw('autre-libre', 'foyer-b', []), undefined, HOME),
  ]
  recipes[4].ingredients = [{ position: 0, ingredient_id: null, name: 'Coriandre fraîche', quantity: 1, unit: null, note: null }]

  it('montre tous les plats partagés sans aliment évité', () => {
    expect(visibleRecipes(recipes, [], ings)).toHaveLength(5)
  })

  it("retire les plats d'autres foyers qui contiennent un aliment évité (id ou groupe)", () => {
    const slugs = (avoided: string[]) => visibleRecipes(recipes, avoided, ings).map((r) => r.slug)
    expect(slugs(['groupe:porc'])).toEqual(['seed-lardons', 'nous-lardons', 'autre-coriandre', 'autre-libre'])
    expect(slugs(['coriandre'])).toEqual(['seed-lardons', 'nous-lardons', 'autre-lardons'])
  })
})
