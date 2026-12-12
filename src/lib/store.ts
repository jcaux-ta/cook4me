import { createClient, type SupabaseClient, type Session } from '@supabase/supabase-js'
import type { Ingredient, Recipe, RecipeDraft } from './types'
import seed from '../seed/seed.json'

// Projet Supabase du foyer. La clé « publishable » est faite pour être publique : la sécurité
// repose sur les règles d'accès (table members). Ne JAMAIS mettre ici la clé secrète / service_role.
// VITE_DEMO=1 force le mode démo (données locales), par exemple pour tester sans compte.
const DEFAULT_URL = 'https://yoelvayfyxcwuxygjtnx.supabase.co'
const DEFAULT_PUBLISHABLE_KEY = 'sb_publishable_dAnH0TbFVtyExkBQVN7AXw_3hw296Sn'
const demoForced = import.meta.env.VITE_DEMO === '1'
const url = demoForced ? undefined : ((import.meta.env.VITE_SUPABASE_URL as string | undefined) ?? DEFAULT_URL)
const anonKey = demoForced ? undefined : ((import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY ?? import.meta.env.VITE_SUPABASE_ANON_KEY ?? DEFAULT_PUBLISHABLE_KEY) as string | undefined)

export const supabase: SupabaseClient | null = url && anonKey
  ? createClient(url, anonKey, { auth: { persistSession: true, autoRefreshToken: true } })
  : null

/** Sans clés Supabase, l'app tourne en « mode démo » : données de départ gardées sur cet appareil. */
export const isDemo = !supabase

export interface Settings {
  budget_target: number
  budget_cap: number
  price_coefficient: number
  default_servings: number
}
export const DEFAULT_SETTINGS: Settings = { budget_target: 100, budget_cap: 120, price_coefficient: 1, default_servings: 4 }

export interface AllData { ingredients: Ingredient[]; recipes: Recipe[]; settings: Settings }

export function slugify(s: string): string {
  return s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase()
    .replace(/œ/g, 'oe').replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '')
}

const now = () => new Date().toISOString()

// ---------------------------------------------------------------------------
// Mode démo (localStorage)
// ---------------------------------------------------------------------------
const DEMO_KEY = 'cook4me-demo-v2'

type SeedRecipe = (typeof seed.recipes)[number]

function seedToRecipe(r: SeedRecipe): Recipe {
  return {
    id: r.slug, slug: r.slug, kind: 'recette', title: r.title, category: r.category as Recipe['category'],
    family: r.family, starch: r.starch, seasons: r.seasons, servings: 4, prep_min: r.prep_min, cook_min: r.cook_min,
    rest_min: null, lunchbox: r.lunchbox, reheats: r.reheats, vessel: r.vessel, mold_size: null, steps: r.steps,
    notes: null, image_url: null, source: null, liked: false, disliked: false, pinned: false, hidden: false, archived: false, is_seed: true,
    created_at: now(), updated_at: now(),
    ingredients: r.ingredients.map((it, position) => ({ ...it, position, name: null, unit: (it.unit ?? null) as Recipe['ingredients'][number]['unit'] })),
  }
}

function demoLoad(): AllData {
  const raw = localStorage.getItem(DEMO_KEY)
  if (raw) return JSON.parse(raw)
  const data: AllData = {
    ingredients: seed.ingredients as Ingredient[],
    recipes: seed.recipes.map(seedToRecipe),
    settings: DEFAULT_SETTINGS,
  }
  localStorage.setItem(DEMO_KEY, JSON.stringify(data))
  return data
}
function demoSave(data: AllData) { localStorage.setItem(DEMO_KEY, JSON.stringify(data)) }

// ---------------------------------------------------------------------------
// API commune
// ---------------------------------------------------------------------------
export async function getSession(): Promise<Session | null> {
  if (!supabase) return null
  const { data } = await supabase.auth.getSession()
  return data.session
}

export async function signIn(email: string, password: string) {
  if (!supabase) return
  const { error } = await supabase.auth.signInWithPassword({ email, password })
  if (error) throw new Error(error.message === 'Invalid login credentials' ? 'E-mail ou mot de passe incorrect.' : error.message)
}

export async function signOut() { await supabase?.auth.signOut() }

export async function loadAll(): Promise<AllData> {
  if (!supabase) return demoLoad()
  const [ings, recs, sets] = await Promise.all([
    supabase.from('ingredients').select('*').order('name'),
    supabase.from('recipes').select('*, ingredients:recipe_ingredients(*)').eq('archived', false).order('title'),
    supabase.from('settings').select('*'),
  ])
  for (const r of [ings, recs, sets]) if (r.error) throw new Error(r.error.message)
  const settings = { ...DEFAULT_SETTINGS }
  for (const s of sets.data ?? []) (settings as unknown as Record<string, number>)[s.key] = Number(s.value)
  const recipes = (recs.data as Recipe[]).map((r) => ({
    ...r,
    ingredients: [...r.ingredients].sort((a, b) => a.position - b.position).map((i) => ({ ...i, quantity: i.quantity === null ? null : Number(i.quantity) })),
  }))
  const ingredients = (ings.data as Ingredient[]).map((i) => ({
    ...i,
    price: i.price === null ? null : Number(i.price),
    pack_size: i.pack_size === null ? null : Number(i.pack_size),
    grams_per_cc: i.grams_per_cc === null ? null : Number(i.grams_per_cc),
  }))
  return { ingredients, recipes, settings }
}

export async function setRecipeFlags(id: string, flags: Partial<Pick<Recipe, 'liked' | 'disliked' | 'pinned' | 'hidden' | 'archived'>>) {
  if (!supabase) {
    const d = demoLoad()
    d.recipes = d.recipes.map((r) => (r.id === id ? { ...r, ...flags, updated_at: now() } : r))
    if (flags.archived) d.recipes = d.recipes.filter((r) => r.id !== id)
    return demoSave(d)
  }
  const { error } = await supabase.from('recipes').update(flags).eq('id', id)
  if (error) throw new Error(error.message)
}

function uniqueSlug(title: string, taken: Set<string>): string {
  const base = slugify(title) || 'recette'
  let slug = base
  for (let n = 2; taken.has(slug); n++) slug = `${base}-${n}`
  return slug
}

export async function saveRecipe(draft: RecipeDraft): Promise<Recipe> {
  const { ingredients, ...fields } = draft
  const cleanIngredients = ingredients
    .filter((i) => i.ingredient_id || (i.name && i.name.trim()))
    .map((i, position) => ({ position, ingredient_id: i.ingredient_id, name: i.ingredient_id ? null : i.name, quantity: i.quantity, unit: i.unit, note: i.note }))

  if (!supabase) {
    const d = demoLoad()
    const existing = draft.id ? d.recipes.find((r) => r.id === draft.id) : undefined
    const slug = existing?.slug ?? uniqueSlug(draft.title, new Set(d.recipes.map((r) => r.slug)))
    const recipe: Recipe = {
      liked: false, disliked: false, pinned: false, hidden: false, archived: false, is_seed: false, created_at: now(),
      ...existing, ...fields, id: existing?.id ?? slug, slug, updated_at: now(), ingredients: cleanIngredients,
    }
    d.recipes = existing ? d.recipes.map((r) => (r.id === recipe.id ? recipe : r)) : [...d.recipes, recipe]
    demoSave(d)
    return recipe
  }

  let id = draft.id
  const row = { ...fields }
  delete (row as Partial<RecipeDraft>).id
  delete (row as Partial<RecipeDraft>).slug
  if (id) {
    const { error } = await supabase.from('recipes').update(row).eq('id', id)
    if (error) throw new Error(error.message)
  } else {
    const { data: slugs } = await supabase.from('recipes').select('slug')
    const slug = uniqueSlug(draft.title, new Set((slugs ?? []).map((s) => s.slug as string)))
    const { data, error } = await supabase.from('recipes').insert({ ...row, slug }).select('id').single()
    if (error) throw new Error(error.message)
    id = data.id as string
  }
  const del = await supabase.from('recipe_ingredients').delete().eq('recipe_id', id)
  if (del.error) throw new Error(del.error.message)
  if (cleanIngredients.length) {
    const ins = await supabase.from('recipe_ingredients').insert(cleanIngredients.map((i) => ({ ...i, recipe_id: id })))
    if (ins.error) throw new Error(ins.error.message)
  }
  const { data, error } = await supabase.from('recipes').select('*, ingredients:recipe_ingredients(*)').eq('id', id).single()
  if (error) throw new Error(error.message)
  return { ...(data as Recipe), ingredients: (data as Recipe).ingredients.sort((a, b) => a.position - b.position) }
}

export async function saveIngredient(ing: Ingredient): Promise<void> {
  if (!supabase) {
    const d = demoLoad()
    const exists = d.ingredients.some((i) => i.id === ing.id)
    d.ingredients = exists ? d.ingredients.map((i) => (i.id === ing.id ? ing : i)) : [...d.ingredients, ing]
    return demoSave(d)
  }
  const { error } = await supabase.from('ingredients').upsert(ing)
  if (error) throw new Error(error.message)
}

export async function saveSetting(key: keyof Settings, value: number) {
  if (!supabase) {
    const d = demoLoad()
    d.settings = { ...d.settings, [key]: value }
    return demoSave(d)
  }
  const { error } = await supabase.from('settings').upsert({ key, value })
  if (error) throw new Error(error.message)
}

export function resetDemo() { localStorage.removeItem(DEMO_KEY) }

/** Réduit une photo (1200 px max, JPEG) puis l'envoie dans Supabase Storage. En démo : image intégrée. */
export async function uploadPhoto(file: File): Promise<string> {
  const blob = await resizeImage(file, 1200)
  if (!supabase) {
    return await new Promise((res) => { const r = new FileReader(); r.onload = () => res(r.result as string); r.readAsDataURL(blob) })
  }
  const path = `${crypto.randomUUID()}.jpg`
  const { error } = await supabase.storage.from('photos').upload(path, blob, { contentType: 'image/jpeg' })
  if (error) throw new Error(error.message)
  return supabase.storage.from('photos').getPublicUrl(path).data.publicUrl
}

async function resizeImage(file: File, max: number): Promise<Blob> {
  const bitmap = await createImageBitmap(file)
  const scale = Math.min(1, max / Math.max(bitmap.width, bitmap.height))
  const canvas = document.createElement('canvas')
  canvas.width = Math.round(bitmap.width * scale)
  canvas.height = Math.round(bitmap.height * scale)
  canvas.getContext('2d')!.drawImage(bitmap, 0, 0, canvas.width, canvas.height)
  return await new Promise((res) => canvas.toBlob((b) => res(b!), 'image/jpeg', 0.82))
}
