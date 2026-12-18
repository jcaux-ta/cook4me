import type { Ingredient, Recipe } from './types'
import { foodGroupOf, guessFoodGroup, normalizeText, type FoodGroup } from './foods'

// ---------------------------------------------------------------------------
// Aliments évités (réglage `avoided_foods`)
// ---------------------------------------------------------------------------
// Format : string[] (JSON dans la table settings), chaque entrée est
//   - soit un id d'ingrédient du catalogue : "coriandre", "champignon"
//   - soit un groupe préfixé par "groupe:"  : "groupe:porc", "groupe:fruits-de-mer"
// Un plat qui contient un aliment évité n'est jamais proposé dans le menu.

export const GROUP_PREFIX = 'groupe:'

export interface AvoidGroup {
  id: string
  label: string
  emoji: string
  /** groupes d'aliments concernés (colonne food_group des ingrédients) */
  groups?: FoodGroup[]
  /** mots repérés dans le nom de l'ingrédient (texte sans accents, en minuscules) */
  words?: RegExp
}

export const AVOID_GROUPS: AvoidGroup[] = [
  { id: 'porc', label: 'Porc et charcuterie', emoji: '🐖', groups: ['porc', 'charcuterie'] },
  { id: 'viande-rouge', label: 'Bœuf, veau, agneau', emoji: '🐄', groups: ['viande-rouge'] },
  { id: 'volaille', label: 'Volaille', emoji: '🐔', groups: ['volaille'] },
  { id: 'viande', label: 'Toute viande', emoji: '🥩', groups: ['viande-rouge', 'volaille', 'porc', 'charcuterie'] },
  { id: 'poisson', label: 'Poisson', emoji: '🐟', groups: ['poisson-maigre', 'poisson-gras'], words: /sauce poisson|nuoc/ },
  { id: 'fruits-de-mer', label: 'Fruits de mer', emoji: '🦐', groups: ['fruits-de-mer'] },
  { id: 'oeuf', label: 'Œufs', emoji: '🥚', groups: ['oeuf'], words: /nouilles chinoises aux oeufs|aux oeufs/ },
  { id: 'fromage', label: 'Fromage', emoji: '🧀', groups: ['fromage'], words: /pesto/ },
  { id: 'gluten', label: 'Gluten (blé, orge, seigle)', emoji: '🌾', words: /\bble\b|farine(?! de (riz|mais|sarrasin|pois))|pates?\b|spaghetti|tagliatelle|coquillette|lasagne|penne|fusilli|nouilles chinoises|nouilles aux oeufs|semoule|couscous|boulgour|chapelure|pain|biere|seigle|orge|epeautre|gnocchi|sauce soja|pate brisee|pate feuilletee|biscuit/ },
  { id: 'fruits-a-coque', label: 'Fruits à coque', emoji: '🌰', words: /amande|noisette|noix|pistache|cajou|pecan|macadamia|pignon|pesto/ },
  { id: 'arachide', label: 'Arachide', emoji: '🥜', words: /cacahu|arachide/ },
  { id: 'soja', label: 'Soja', emoji: '🫘', groups: ['soja'], words: /soja/ },
  { id: 'champignons', label: 'Champignons', emoji: '🍄', words: /champignon|cepe|girolle|shiitake|pleurote|morille/ },
  { id: 'alcool', label: 'Alcool (vin, bière)', emoji: '🍷', words: /\bvin\b|biere|cidre|rhum|cognac|porto|calvados|alcool/ },
  { id: 'piment', label: 'Plats pimentés', emoji: '🌶️', words: /piment|harissa|chili|cayenne|tabasco|sriracha/ },
]

export const avoidGroupById = (id: string) => AVOID_GROUPS.find((g) => g.id === id)

/** Libellé lisible d'une entrée du réglage. */
export function avoidedLabel(entry: string, ingredients: Map<string, Ingredient>): string {
  if (entry.startsWith(GROUP_PREFIX)) return avoidGroupById(entry.slice(GROUP_PREFIX.length))?.label ?? entry.slice(GROUP_PREFIX.length)
  return ingredients.get(entry)?.name ?? entry
}

interface Line { name: string; group: FoodGroup | null; id: string | null }

function lineOf(ri: Recipe['ingredients'][number], ingredients: Map<string, Ingredient>): Line | null {
  const ing = ri.ingredient_id ? ingredients.get(ri.ingredient_id) : undefined
  if (ing) return { name: normalizeText(`${ing.name} ${ing.id.replace(/-/g, ' ')}`), group: foodGroupOf(ing), id: ing.id }
  if (ri.name?.trim()) return { name: normalizeText(ri.name), group: guessFoodGroup(ri.name), id: ri.ingredient_id }
  return null
}

function matches(entry: string, line: Line, ingredients: Map<string, Ingredient>): boolean {
  if (entry.startsWith(GROUP_PREFIX)) {
    const g = avoidGroupById(entry.slice(GROUP_PREFIX.length))
    if (!g) return false
    return (!!line.group && !!g.groups?.includes(line.group)) || (!!g.words && g.words.test(line.name))
  }
  if (line.id === entry) return true
  // Ligne en texte libre : on compare au nom de l'ingrédient évité (« coriandre » ↔ « coriandre fraîche »)
  if (line.id) return false
  const ing = ingredients.get(entry)
  const key = normalizeText(ing?.name ?? entry.replace(/-/g, ' ')).split(/[ (,’']/)[0]
  return key.length >= 3 && line.name.includes(key)
}

/**
 * Aliments évités présents dans une recette.
 * Renvoie les libellés des entrées du réglage qui posent problème (vide = la recette est permise).
 */
export function recipeAvoidedBy(recipe: Pick<Recipe, 'ingredients'>, avoided: string[] | null | undefined, ingredients: Map<string, Ingredient>): string[] {
  if (!avoided?.length) return []
  const lines = recipe.ingredients.map((ri) => lineOf(ri, ingredients)).filter(Boolean) as Line[]
  return avoided.filter((entry) => lines.some((l) => matches(entry, l, ingredients))).map((e) => avoidedLabel(e, ingredients))
}

export function isRecipeAllowed(recipe: Pick<Recipe, 'ingredients'>, avoided: string[] | null | undefined, ingredients: Map<string, Ingredient>): boolean {
  return recipeAvoidedBy(recipe, avoided, ingredients).length === 0
}
