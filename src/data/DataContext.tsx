import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import type { Ingredient, Recipe, RecipeDraft } from '../lib/types'
import * as store from '../lib/store'
import { useLiveRefresh } from '../lib/live'
import type { PantryItem } from '../lib/menu'
import { visibleRecipes } from '../lib/sharing'

interface DataState {
  loading: boolean
  error: string | null
  /** fiches visibles : les plats des autres foyers qui contiennent un aliment évité sont retirés */
  recipes: Recipe[]
  /** toutes les fiches chargées, pour retrouver un plat d'un ancien menu même s'il est retiré */
  recipeById: Map<string, Recipe>
  /** plats d'autres foyers retirés parce qu'ils contiennent un aliment évité */
  avoidedSharedCount: number
  ingredients: Ingredient[]
  ingredientMap: Map<string, Ingredient>
  settings: store.Settings
  pantry: PantryItem[]
  savePantryItem: (p: Omit<PantryItem, 'id'> & { id?: string }) => Promise<void>
  deletePantryItem: (id: string) => Promise<void>
  reload: () => Promise<void>
  toggleLike: (r: Recipe) => Promise<void>
  togglePin: (r: Recipe) => Promise<void>
  toggleDislike: (r: Recipe) => Promise<void>
  toggleHidden: (r: Recipe) => Promise<void>
  saveRecipe: (d: RecipeDraft) => Promise<Recipe>
  archiveRecipe: (id: string) => Promise<void>
  saveNotes: (r: Recipe, notes: string | null) => Promise<void>
  saveIngredient: (i: Ingredient) => Promise<void>
  saveSetting: <K extends keyof store.Settings>(k: K, v: store.Settings[K]) => Promise<void>
}

const Ctx = createContext<DataState | null>(null)

export function DataProvider({ children }: { children: ReactNode }) {
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [recipes, setRecipes] = useState<Recipe[]>([])
  const [ingredients, setIngredients] = useState<Ingredient[]>([])
  const [settings, setSettings] = useState<store.Settings>(store.DEFAULT_SETTINGS)
  const [pantry, setPantry] = useState<PantryItem[]>([])

  const reload = useCallback(async () => {
    try {
      const [d, p] = await Promise.all([store.loadAll(), store.loadPantry()])
      setPantry(p)
      setRecipes(d.recipes)
      setIngredients(d.ingredients)
      setSettings(d.settings)
      setError(null)
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e))
    } finally {
      setLoading(false)
    }
  }, [])

  useEffect(() => { reload() }, [reload])
  // Données partagées à deux : on relit quand l'autre téléphone modifie quelque chose
  // et quand l'app revient au premier plan.
  useLiveRefresh(['recipes', 'pantry', 'settings'], reload, 0)

  const patch = (id: string, p: Partial<Recipe>) => setRecipes((rs) => rs.map((r) => (r.id === id ? { ...r, ...p } : r)))

  const ingredientMap = useMemo(() => new Map(ingredients.map((i) => [i.id, i])), [ingredients])
  // Plats partagés par les autres foyers : on ne montre pas ceux qui contiennent un aliment qu'on évite.
  const visible = useMemo(() => visibleRecipes(recipes, settings.avoided_foods, ingredientMap), [recipes, settings.avoided_foods, ingredientMap])

  const value = useMemo<DataState>(() => ({
    loading, error, ingredients, settings, pantry, reload, ingredientMap,
    recipes: visible,
    recipeById: new Map(recipes.map((r) => [r.id, r])),
    avoidedSharedCount: recipes.length - visible.length,
    async toggleLike(r) {
      const next = { liked: !r.liked, disliked: r.liked ? r.disliked : false }
      patch(r.id, next)
      try { await store.setRecipeFlags(r.id, next) } catch (e) { patch(r.id, { liked: r.liked, disliked: r.disliked }); throw e }
    },
    async toggleDislike(r) {
      const next = { disliked: !r.disliked, liked: r.disliked ? r.liked : false }
      patch(r.id, next)
      try { await store.setRecipeFlags(r.id, next) } catch (e) { patch(r.id, { liked: r.liked, disliked: r.disliked }); throw e }
    },
    async toggleHidden(r) {
      // Une recette masquée n'est plus imposée au prochain menu.
      const next = { hidden: !r.hidden, pinned: r.hidden ? r.pinned : false }
      patch(r.id, next)
      try { await store.setRecipeFlags(r.id, next) } catch (e) { patch(r.id, { hidden: r.hidden, pinned: r.pinned }); throw e }
    },
    async togglePin(r) {
      patch(r.id, { pinned: !r.pinned })
      try { await store.setRecipeFlags(r.id, { pinned: !r.pinned }) } catch (e) { patch(r.id, { pinned: r.pinned }); throw e }
    },
    async saveRecipe(d) {
      const saved = await store.saveRecipe(d)
      setRecipes((rs) => {
        const exists = rs.some((r) => r.id === saved.id)
        const next = exists ? rs.map((r) => (r.id === saved.id ? saved : r)) : [...rs, saved]
        return next.sort((a, b) => a.title.localeCompare(b.title, 'fr'))
      })
      return saved
    },
    async saveNotes(r, notes) {
      patch(r.id, { notes })
      try { await store.saveRecipeNotes(r.id, notes) } catch (e) { patch(r.id, { notes: r.notes }); throw e }
    },
    async archiveRecipe(id) {
      await store.setRecipeFlags(id, { archived: true })
      setRecipes((rs) => rs.filter((r) => r.id !== id))
    },
    async saveIngredient(i) {
      await store.saveIngredient(i)
      setIngredients((is) => {
        const exists = is.some((x) => x.id === i.id)
        return (exists ? is.map((x) => (x.id === i.id ? i : x)) : [...is, i]).sort((a, b) => a.name.localeCompare(b.name, 'fr'))
      })
    },
    async savePantryItem(p) {
      const saved = await store.savePantryItem(p)
      setPantry((ps) => (ps.some((x) => x.id === saved.id) ? ps.map((x) => (x.id === saved.id ? saved : x)) : [saved, ...ps]))
    },
    async deletePantryItem(id) {
      await store.deletePantryItem(id)
      setPantry((ps) => ps.filter((x) => x.id !== id))
    },
    async saveSetting(k, v) {
      await store.saveSetting(k, v)
      setSettings((s) => ({ ...s, [k]: v }))
    },
  }), [loading, error, recipes, visible, ingredients, ingredientMap, settings, pantry, reload])

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>
}

export function useData(): DataState {
  const v = useContext(Ctx)
  if (!v) throw new Error('useData hors de DataProvider')
  return v
}
