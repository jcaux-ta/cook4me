export type Category = 'viande' | 'poisson' | 'vegetarien'
export type BaseUnit = 'g' | 'ml' | 'piece'
export type QtyUnit = BaseUnit | 'cs' | 'cc' | 'pincee' | 'qs'

export interface Ingredient {
  id: string
  name: string
  aisle: string
  unit: BaseUnit
  price: number | null
  pack_size: number | null
  pack_label: string | null
  is_staple: boolean
  is_seasoning: boolean
  plural_name: string | null
  piece_singular: string | null
  piece_plural: string | null
  grams_per_cc: number | null
  /** poids moyen d'une pièce (g), quand une pièce s'achète au poids (oignon, chou-fleur…) */
  piece_weight?: number | null
  /** Apports pour 100 g (ou 100 ml si unit = ml). null = inconnu. */
  kcal?: number | null
  protein_g?: number | null
  carbs_g?: number | null
  fat_g?: number | null
  fiber_g?: number | null
  /** poids d'une pièce en g pour la nutrition (boîtes : poids égoutté) */
  unit_weight?: number | null
  /** groupe d'aliments (volaille, legumineuse, legume…), voir FOOD_GROUPS */
  food_group?: string | null
}

export interface RecipeIngredient {
  id?: string
  position: number
  ingredient_id: string | null
  name: string | null
  quantity: number | null
  /** null = unité de base de l'ingrédient */
  unit: QtyUnit | null
  note: string | null
}

export interface Recipe {
  id: string
  slug: string
  kind: 'recette' | 'gateau'
  title: string
  category: Category | null
  family: string | null
  starch: string | null
  seasons: string[]
  servings: number
  prep_min: number | null
  cook_min: number | null
  rest_min: number | null
  lunchbox: boolean
  reheats: boolean
  vessel: string | null
  /** appareils nécessaires (four, mixeur…), voir EQUIPMENT */
  equipment: string[]
  mold_size: string | null
  steps: string[]
  notes: string | null
  /** astuces, variantes et conservation (fiches de départ) */
  tips?: string | null
  image_url: string | null
  source: string | null
  liked: boolean
  /** « Je n'aime pas » : proposée moins souvent dans les menus */
  disliked: boolean
  pinned: boolean
  /** Masquée : n'apparaît plus dans les listes ni dans les menus (récupérable) */
  hidden: boolean
  archived: boolean
  is_seed: boolean
  /** foyer qui a ajouté la fiche (null = recette de départ) */
  household_id?: string | null
  /** d'où vient la fiche, vu de notre foyer : recette de départ, ajoutée par nous, ou par un autre foyer */
  owner: 'seed' | 'mine' | 'other'
  /** notre foyer peut modifier ou supprimer la fiche */
  editable: boolean
  created_at: string
  updated_at: string
  ingredients: RecipeIngredient[]
}

export type RecipeDraft = Omit<Recipe, 'id' | 'slug' | 'created_at' | 'updated_at' | 'liked' | 'disliked' | 'pinned' | 'hidden' | 'archived' | 'is_seed' | 'household_id' | 'owner' | 'editable'> & {
  id?: string
  slug?: string
}
