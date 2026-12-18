import type { Ingredient, Recipe } from './types'
import { isRecipeAllowed } from './avoid'

// Recettes partagées entre foyers.
// Les fiches (titre, ingrédients, étapes…) sont communes à tous les foyers ; likes, épingles,
// « bof », masquées et notes sont propres à chaque foyer (table recipe_flags).

export interface Household { id: string; edits_library: boolean }
export interface FlagRow { recipe_id: string; liked: boolean; disliked: boolean; pinned: boolean; hidden: boolean; notes: string | null }

/** Fiche telle que la voit notre foyer : nos marques, sa provenance, et si on peut la modifier. */
export function withFlags(r: Recipe, f: FlagRow | undefined, home: Household): Recipe {
  const owner: Recipe['owner'] = r.household_id == null ? 'seed' : r.household_id === home.id ? 'mine' : 'other'
  return {
    ...r,
    liked: f?.liked ?? false, disliked: f?.disliked ?? false, pinned: f?.pinned ?? false, hidden: f?.hidden ?? false, notes: f?.notes ?? null,
    owner, editable: owner === 'mine' || (owner === 'seed' && home.edits_library),
    equipment: r.equipment ?? [],
    ingredients: [...r.ingredients].sort((a, b) => a.position - b.position).map((i) => ({ ...i, quantity: i.quantity === null ? null : Number(i.quantity) })),
  }
}

/**
 * Fiches à montrer : les plats des autres foyers qui contiennent un aliment qu'on évite sont retirés.
 * Nos propres fiches et les recettes de départ restent (le générateur de menus les filtre de son côté).
 */
export function visibleRecipes(recipes: Recipe[], avoided: string[] | null | undefined, ingredients: Map<string, Ingredient>): Recipe[] {
  if (!avoided?.length) return recipes
  return recipes.filter((r) => r.owner !== 'other' || isRecipeAllowed(r, avoided, ingredients))
}
