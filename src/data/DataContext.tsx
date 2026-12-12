import { createContext, useCallback, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'
import type { Ingredient, Recipe, RecipeDraft } from '../lib/types'
import * as store from '../lib/store'

interface DataState {
  loading: boolean
  error: string | null
  recipes: Recipe[]
  ingredients: Ingredient[]
  ingredientMap: Map<string, Ingredient>
  settings: store.Settings
  reload: () => Promise<void>
  toggleLike: (r: Recipe) => Promise<void>
  togglePin: (r: Recipe) => Promise<void>
  toggleDislike: (r: Recipe) => Promise<void>
  toggleHidden: (r: Recipe) => Promise<void>
  saveRecipe: (d: RecipeDraft) => Promise<Recipe>
  archiveRecipe: (id: string) => Promise<void>
  saveIngredient: (i: Ingredient) => Promise<void>
  saveSetting: (k: keyof store.Settings, v: number) => Promise<void>
}

const Ctx = createContext<DataState | null>(null)

export function DataProvider({ children }: { children: ReactNode }) {
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)
  const [recipes, setRecipes] = useState<Recipe[]>([])
  const [ingredients, setIngredients] = useState<Ingredient[]>([])
  const [settings, setSettings] = useState<store.Settings>(store.DEFAULT_SETTINGS)

  const reload = useCallback(async () => {
    try {
      const d = await store.loadAll()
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

  useEffect(() => {
    reload()
    // Données partagées à deux : on rafraîchit quand l'app revient au premier plan.
    const onVisible = () => { if (document.visibilityState === 'visible') reload() }
    document.addEventListener('visibilitychange', onVisible)
    return () => document.removeEventListener('visibilitychange', onVisible)
  }, [reload])

  const patch = (id: string, p: Partial<Recipe>) => setRecipes((rs) => rs.map((r) => (r.id === id ? { ...r, ...p } : r)))

  const value = useMemo<DataState>(() => ({
    loading, error, recipes, ingredients, settings, reload,
    ingredientMap: new Map(ingredients.map((i) => [i.id, i])),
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
    async saveSetting(k, v) {
      await store.saveSetting(k, v)
      setSettings((s) => ({ ...s, [k]: v }))
    },
  }), [loading, error, recipes, ingredients, settings, reload])

  return <Ctx.Provider value={value}>{children}</Ctx.Provider>
}

export function useData(): DataState {
  const v = useContext(Ctx)
  if (!v) throw new Error('useData hors de DataProvider')
  return v
}
