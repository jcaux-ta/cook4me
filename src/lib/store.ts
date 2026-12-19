import { createClient, type SupabaseClient, type Session } from '@supabase/supabase-js'
import type { Ingredient, Recipe, RecipeDraft } from './types'
import seed from '../seed/seed.json'
import type { GenerateOptions, Menu, MenuDay, MenuHistory, PantryItem } from './menu'
import { addDays } from './menu'
import { DEFAULT_MENU_SHARE, type Person } from './needs'
import { DEFAULT_MIX, type CategoryMix } from './planner/targets'
import type { ShoppingItem } from './shopping'
import { initLive, notifyChange, setLiveRoom } from './live'
import { withFlags, type FlagRow, type Household } from './sharing'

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

initLive(supabase)

/** Sans clés Supabase, l'app tourne en « mode démo » : données de départ gardées sur cet appareil. */
export const isDemo = !supabase

export interface Settings {
  budget_target: number
  budget_cap: number
  price_coefficient: number
  default_servings: number
  /** appareils qu'on a ; null = pas encore renseigné (tout est permis) */
  equipment: string[] | null
  /** aliments évités : ids d'ingrédients ou groupes « groupe:… » (voir avoid.ts) */
  avoided_foods: string[]
  /** personnes du foyer et leurs besoins de la journée (kcal) ; [] = pas encore renseigné */
  people: Person[]
  /** part de la journée couverte par le déjeuner + le dîner (0,65 = 65 %) */
  menu_share: number
  /** quantités des recettes ajustées aux besoins */
  adjust_portions: boolean
  /** recettes par semaine : viande, poisson, végétarien */
  menu_mix: CategoryMix
  /** temps max (préparation + cuisson) du lundi au vendredi, en minutes ; 0 = sans limite */
  weekday_max_minutes: number
}
export const DEFAULT_SETTINGS: Settings = {
  budget_target: 100, budget_cap: 120, price_coefficient: 1, default_servings: 4, equipment: null,
  avoided_foods: [], people: [], menu_share: DEFAULT_MENU_SHARE, adjust_portions: true, menu_mix: { ...DEFAULT_MIX }, weekday_max_minutes: 0,
}

/** Lit la valeur d'un réglage (colonne JSON) selon le type de sa valeur par défaut. */
export function readSetting(settings: Settings, key: string, value: unknown): void {
  const out = settings as unknown as Record<string, unknown>
  const def = (DEFAULT_SETTINGS as unknown as Record<string, unknown>)[key]
  if (key === 'equipment') out[key] = Array.isArray(value) ? value : null
  else if (Array.isArray(def)) out[key] = Array.isArray(value) ? value : def
  else if (typeof def === 'boolean') out[key] = value === true || value === 'true'
  else if (def !== null && typeof def === 'object') out[key] = value && typeof value === 'object' && !Array.isArray(value) ? { ...def, ...value } : def
  else {
    const n = Number(value)
    out[key] = Number.isFinite(n) ? n : def
  }
}

/** Réglages de la génération du menu (budget, appareils, aliments évités, besoins…). */
export function planOptions(s: Settings): GenerateOptions {
  return {
    budgetTarget: s.budget_target, budgetCap: s.budget_cap, coefficient: s.price_coefficient, equipment: s.equipment,
    avoided: s.avoided_foods, people: s.people, menuShare: s.menu_share, adjustPortions: s.adjust_portions,
    mix: s.menu_mix, weekdayMaxMinutes: s.weekday_max_minutes,
  }
}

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
    rest_min: r.rest_min ?? null, lunchbox: r.lunchbox, reheats: r.reheats, vessel: r.vessel, equipment: r.equipment ?? [], mold_size: null, steps: r.steps,
    notes: null, tips: r.tips ?? null, image_url: null, source: null, liked: false, disliked: false, pinned: false, hidden: false, archived: false, is_seed: true,
    household_id: null, owner: 'seed', editable: true, created_at: now(), updated_at: now(),
    ingredients: r.ingredients.map((it, position) => ({ ...it, position, name: null, unit: (it.unit ?? null) as Recipe['ingredients'][number]['unit'] })),
  }
}

function demoLoad(): AllData {
  const raw = localStorage.getItem(DEMO_KEY)
  if (raw) {
    const d = JSON.parse(raw) as AllData
    const out = {
      ...d, settings: { ...DEFAULT_SETTINGS, ...d.settings },
      recipes: d.recipes.map((r) => ({ ...r, equipment: r.equipment ?? [], owner: r.owner ?? (r.is_seed ? 'seed' : 'mine'), editable: true })),
    }
    return localStorage.getItem(DEMO_SEED_KEY) === SEED_VERSION ? out : refreshDemoSeed(out)
  }
  const data: AllData = {
    ingredients: seed.ingredients as Ingredient[],
    recipes: seed.recipes.map(seedToRecipe),
    settings: DEFAULT_SETTINGS,
  }
  localStorage.setItem(DEMO_KEY, JSON.stringify(data))
  localStorage.setItem(DEMO_SEED_KEY, SEED_VERSION)
  return data
}
// Nouvelle version des données de départ : on ajoute les ingrédients et fiches manquants et on met à jour
// le contenu des fiches de départ (étapes, quantités, notes) en gardant likes, épingles et masquages.
const DEMO_SEED_KEY = 'cook4me-demo-seed'
const SEED_VERSION = String(seed.recipes.length) + '-' + String(seed.ingredients.length) + '-v5'
function refreshDemoSeed(d: AllData): AllData {
  const seedIngs = new Map((seed.ingredients as Ingredient[]).map((i) => [i.id, i]))
  const ingredients = d.ingredients.map((i) => {
    const s = seedIngs.get(i.id)
    return s ? { ...i, kcal: s.kcal, protein_g: s.protein_g, carbs_g: s.carbs_g, fat_g: s.fat_g, fiber_g: s.fiber_g, unit_weight: s.unit_weight, food_group: s.food_group } : i
  })
  for (const s of seedIngs.values()) if (!ingredients.some((i) => i.id === s.id)) ingredients.push(s)
  const fresh = new Map(seed.recipes.map((r) => [r.slug, seedToRecipe(r)]))
  const recipes = d.recipes.map((r) => {
    const s = r.is_seed ? fresh.get(r.slug) : undefined
    return s ? { ...s, id: r.id, liked: r.liked, disliked: r.disliked, pinned: r.pinned, hidden: r.hidden, created_at: r.created_at } : r
  })
  for (const s of fresh.values()) if (!recipes.some((r) => r.slug === s.slug)) recipes.push(s)
  const data = { ...d, ingredients, recipes }
  demoSave(data)
  localStorage.setItem(DEMO_SEED_KEY, SEED_VERSION)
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
  const [ings, recs, sets, flags, home] = await Promise.all([
    supabase.from('ingredients').select('*').order('name'),
    supabase.from('recipes').select('*, ingredients:recipe_ingredients(*)').eq('archived', false).order('title'),
    supabase.from('settings').select('*'),
    supabase.from('recipe_flags').select('*'),
    supabase.from('households').select('id, edits_library').maybeSingle(),
  ])
  for (const r of [flags, home]) if (r.error) throw new Error(MISSING_UPDATE_5)
  for (const r of [ings, recs, sets]) if (r.error) throw new Error(r.error.message)
  const household = home.data as Household | null
  if (!household) throw new Error('Ce compte n’est rattaché à aucun foyer (colonne household_id de la table members).')
  setLiveRoom(household.id)
  const settings = { ...DEFAULT_SETTINGS }
  for (const s of sets.data ?? []) readSetting(settings, s.key, s.value)
  const flagMap = new Map((flags.data as FlagRow[]).map((f) => [f.recipe_id, f]))
  const recipes = (recs.data as Recipe[]).map((r) => withFlags(r, flagMap.get(r.id), household))
  const ingredients = (ings.data as Ingredient[]).map((i) => ({
    ...i,
    price: i.price === null ? null : Number(i.price),
    pack_size: i.pack_size === null ? null : Number(i.pack_size),
    grams_per_cc: i.grams_per_cc === null ? null : Number(i.grams_per_cc),
    piece_weight: i.piece_weight == null ? i.piece_weight : Number(i.piece_weight),
    kcal: num(i.kcal), protein_g: num(i.protein_g), carbs_g: num(i.carbs_g), fat_g: num(i.fat_g), fiber_g: num(i.fiber_g),
    unit_weight: num(i.unit_weight),
  }))
  return { ingredients, recipes, settings }
}

const MISSING_UPDATE_5 = 'Il manque la mise à jour 5 dans Supabase (supabase/mise-a-jour-5.sql).'

type FlagPatch = Partial<Pick<Recipe, 'liked' | 'disliked' | 'pinned' | 'hidden' | 'notes'>>

async function upsertFlags(id: string, flags: FlagPatch) {
  const { error } = await supabase!.from('recipe_flags').upsert({ recipe_id: id, ...flags }, { onConflict: 'household_id,recipe_id' })
  if (error) throw new Error(/recipe_flags/.test(error.message) ? MISSING_UPDATE_5 : error.message)
}

export async function setRecipeFlags(id: string, flags: FlagPatch & { archived?: boolean }) {
  if (!supabase) {
    const d = demoLoad()
    d.recipes = d.recipes.map((r) => (r.id === id ? { ...r, ...flags, updated_at: now() } : r))
    if (flags.archived) d.recipes = d.recipes.filter((r) => r.id !== id)
    return demoSave(d)
  }
  const { archived, ...own } = flags
  if (archived !== undefined) {
    // Supprimer une fiche la retire pour tous les foyers : seul son foyer peut le faire.
    const { data, error } = await supabase.from('recipes').update({ archived }).eq('id', id).select('id')
    if (error) throw new Error(error.message)
    if (!data?.length) throw new Error('Seul le foyer qui a ajouté cette fiche peut la supprimer.')
  }
  if (Object.keys(own).length) await upsertFlags(id, own)
  notifyChange('recipes')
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
      liked: false, disliked: false, pinned: false, hidden: false, archived: false, is_seed: false, owner: 'mine', editable: true, created_at: now(),
      ...existing, ...fields, id: existing?.id ?? slug, slug, updated_at: now(), ingredients: cleanIngredients,
    }
    d.recipes = existing ? d.recipes.map((r) => (r.id === recipe.id ? recipe : r)) : [...d.recipes, recipe]
    demoSave(d)
    return recipe
  }

  let id = draft.id
  // Les notes sont propres à notre foyer (recipe_flags) ; le reste de la fiche est partagé.
  const { notes, ...row } = fields as typeof fields & Partial<Recipe>
  for (const k of ['id', 'slug', 'owner', 'editable', 'household_id', 'liked', 'disliked', 'pinned', 'hidden', 'archived', 'is_seed', 'created_at', 'updated_at'] as const) {
    delete (row as Partial<Recipe>)[k]
  }
  if (id) {
    const { data, error } = await supabase.from('recipes').update(row).eq('id', id).select('id')
    if (error) throw new Error(error.message)
    if (!data?.length) throw new Error('Seul le foyer qui a ajouté cette fiche peut la modifier. Vous pouvez y ajouter vos notes.')
  } else {
    const { data: slugs } = await supabase.from('recipes').select('slug')
    let slug = uniqueSlug(draft.title, new Set((slugs ?? []).map((s) => s.slug as string)))
    let res = await supabase.from('recipes').insert({ ...row, slug }).select('id').single()
    // Un autre foyer a peut-être un gâteau du même nom (invisible pour nous) : autre adresse.
    if (res.error?.code === '23505') {
      slug = `${slug}-${crypto.randomUUID().slice(0, 4)}`
      res = await supabase.from('recipes').insert({ ...row, slug }).select('id').single()
    }
    if (res.error) throw new Error(res.error.message)
    id = res.data.id as string
  }
  const del = await supabase.from('recipe_ingredients').delete().eq('recipe_id', id)
  if (del.error) throw new Error(del.error.message)
  if (cleanIngredients.length) {
    const ins = await supabase.from('recipe_ingredients').insert(cleanIngredients.map((i) => ({ ...i, recipe_id: id })))
    if (ins.error) throw new Error(ins.error.message)
  }
  await upsertFlags(id, { notes: notes ?? null })
  const [rec, flag, home] = await Promise.all([
    supabase.from('recipes').select('*, ingredients:recipe_ingredients(*)').eq('id', id).single(),
    supabase.from('recipe_flags').select('*').eq('recipe_id', id).maybeSingle(),
    supabase.from('households').select('id, edits_library').single(),
  ])
  for (const r of [rec, flag, home]) if (r.error) throw new Error(r.error.message)
  notifyChange('recipes')
  return withFlags(rec.data as Recipe, (flag.data as FlagRow | null) ?? undefined, home.data as Household)
}

/** Nos notes perso sur une fiche, même quand elle vient d'un autre foyer. */
export async function saveRecipeNotes(id: string, notes: string | null) {
  return setRecipeFlags(id, { notes })
}

export async function saveIngredient(ing: Ingredient): Promise<void> {
  if (!supabase) {
    const d = demoLoad()
    const exists = d.ingredients.some((i) => i.id === ing.id)
    d.ingredients = exists ? d.ingredients.map((i) => (i.id === ing.id ? ing : i)) : [...d.ingredients, ing]
    return demoSave(d)
  }
  // piece_weight n'existe qu'après la mise à jour 4 : on ne l'envoie que s'il sert
  const row: Partial<Ingredient> = { ...ing }
  if (row.piece_weight === undefined) delete row.piece_weight
  // colonnes nutrition : seulement après la mise à jour 6
  for (const k of ['kcal', 'protein_g', 'carbs_g', 'fat_g', 'fiber_g', 'unit_weight', 'food_group'] as const) if (row[k] === undefined) delete row[k]
  const { error } = await supabase.from('ingredients').upsert(row)
  if (error && /piece_weight/.test(error.message)) throw new Error('Il manque la mise à jour 4 dans Supabase (supabase/mise-a-jour-4.sql).')
  if (error && /kcal|protein_g|carbs_g|fat_g|fiber_g|unit_weight|food_group/.test(error.message)) throw new Error('Il manque la mise à jour 6 dans Supabase (supabase/mise-a-jour-6.sql).')
  if (error) throw new Error(error.message)
  notifyChange('recipes')
}

export async function saveSetting<K extends keyof Settings>(key: K, value: Settings[K]) {
  if (!supabase) {
    const d = demoLoad()
    d.settings = { ...d.settings, [key]: value }
    return demoSave(d)
  }
  const { error } = await supabase.from('settings').upsert({ key, value }, { onConflict: 'household_id,key' })
  if (error) throw new Error(error.message)
  notifyChange('settings')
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

// ---------------------------------------------------------------------------
// Frigo et menus
// ---------------------------------------------------------------------------

const DEMO_PANTRY = 'cook4me-demo-pantry'
const DEMO_MENUS = 'cook4me-demo-menus'
const demoGet = <T,>(k: string, d: T): T => { const raw = localStorage.getItem(k); return raw ? JSON.parse(raw) : d }
const demoSet = (k: string, v: unknown) => localStorage.setItem(k, JSON.stringify(v))
const num = (v: unknown) => (v === null || v === undefined ? null : Number(v))

export async function loadPantry(): Promise<PantryItem[]> {
  if (!supabase) return demoGet<PantryItem[]>(DEMO_PANTRY, [])
  const { data, error } = await supabase.from('pantry_items').select('*').order('updated_at', { ascending: false })
  if (error) throw new Error(error.message)
  return (data as PantryItem[]).map((p) => ({ ...p, quantity: num(p.quantity) }))
}

export async function savePantryItem(item: Omit<PantryItem, 'id'> & { id?: string }): Promise<PantryItem> {
  if (!supabase) {
    const list = demoGet<PantryItem[]>(DEMO_PANTRY, [])
    const saved = { ...item, id: item.id ?? crypto.randomUUID() } as PantryItem
    demoSet(DEMO_PANTRY, item.id ? list.map((p) => (p.id === item.id ? saved : p)) : [saved, ...list])
    return saved
  }
  const { data, error } = await supabase.from('pantry_items').upsert(item).select('*').single()
  if (error) throw new Error(error.message)
  notifyChange('pantry')
  return { ...(data as PantryItem), quantity: num((data as PantryItem).quantity) }
}

export async function deletePantryItem(id: string) {
  if (!supabase) return demoSet(DEMO_PANTRY, demoGet<PantryItem[]>(DEMO_PANTRY, []).filter((p) => p.id !== id))
  const { error } = await supabase.from('pantry_items').delete().eq('id', id)
  if (error) throw new Error(error.message)
  notifyChange('pantry')
}

type MenuRow = Omit<Menu, 'days'> & { id: string; menu_days: (MenuDay & { menu_id: string })[] }

function rowToMenu(r: MenuRow): Menu {
  const days = [...r.menu_days].sort((a, b) => a.day.localeCompare(b.day))
    .map(({ day, recipe_id, servings, guests, include_leftovers, locked, skipped }) => ({ day, recipe_id, servings, guests, include_leftovers, locked, ...(skipped ? { skipped: true } : {}) }))
  return { id: r.id, week_start: r.week_start, cake_recipe_id: r.cake_recipe_id, no_cake: r.no_cake, cake_servings: r.cake_servings, status: r.status, receipt_amount: num(r.receipt_amount), days }
}

export async function loadMenu(weekStart: string): Promise<Menu | null> {
  if (!supabase) return demoGet<Record<string, Menu>>(DEMO_MENUS, {})[weekStart] ?? null
  // Un enregistrement de cette semaine est en cours (on vient de toucher le menu puis
  // d'ouvrir une fiche, par exemple) : on attend qu'il soit fini pour relire la bonne version.
  await pendingSaves.get(weekStart)?.catch(() => {})
  const { data, error } = await supabase.from('menus').select('*, menu_days(*)').eq('week_start', weekStart).maybeSingle()
  if (error) throw new Error(error.message)
  return data ? rowToMenu(data as MenuRow) : null
}

/** Enregistrements de menu en cours, par semaine : relire ou réenregistrer attend la fin du précédent. */
const pendingSaves = new Map<string, Promise<unknown>>()

export async function saveMenu(menu: Menu, costs?: { estimated: number; guests: number }): Promise<Menu> {
  if (!supabase) {
    const all = demoGet<Record<string, Menu>>(DEMO_MENUS, {})
    const saved = { ...menu, id: menu.id ?? menu.week_start }
    all[menu.week_start] = saved
    demoSet(DEMO_MENUS, all)
    return saved
  }
  // Les enregistrements d'une même semaine passent l'un après l'autre, dans l'ordre des clics.
  const before = pendingSaves.get(menu.week_start)
  const run = (async () => {
    await before?.catch(() => {})
    return writeMenu(menu, costs)
  })()
  pendingSaves.set(menu.week_start, run)
  try { return await run } finally { if (pendingSaves.get(menu.week_start) === run) pendingSaves.delete(menu.week_start) }
}

async function writeMenu(menu: Menu, costs?: { estimated: number; guests: number }): Promise<Menu> {
  const row = {
    week_start: menu.week_start, cake_recipe_id: menu.cake_recipe_id, no_cake: menu.no_cake, cake_servings: menu.cake_servings,
    status: menu.status, estimated_cost: costs?.estimated ?? null, guests_extra_cost: costs?.guests ?? 0,
  }
  const { data, error } = await supabase!.from('menus').upsert(row, { onConflict: 'household_id,week_start' }).select('id').single()
  if (error) throw new Error(error.message)
  const id = data.id as string
  // Jours mis à jour en place (un jour = une ligne, unique par menu et date) : jamais de moment
  // où le menu n'a plus aucun jour, et rien n'est perdu si le réseau coupe en cours de route.
  // Autrefois on effaçait tous les jours avant de les réécrire : relu entre les deux, le menu
  // apparaissait vide, et le moindre clic l'enregistrait vide pour de bon.
  if (menu.days.length > 0) {
    const ups = await supabase!.from('menu_days').upsert(
      menu.days.map((d) => ({ ...d, skipped: !!d.skipped, menu_id: id })),
      { onConflict: 'menu_id,day' },
    )
    if (ups.error) throw new Error(ups.error.message)
  }
  // Jours qui ne font plus partie du menu (ne devrait pas arriver : une semaine a toujours 7 jours).
  // Un menu sans jour n'efface jamais ceux déjà enregistrés.
  if (menu.days.length > 0) {
    const keep = menu.days.map((d) => `"${d.day}"`).join(',')
    const del = await supabase!.from('menu_days').delete().eq('menu_id', id).not('day', 'in', `(${keep})`)
    if (del.error) throw new Error(del.error.message)
  }
  notifyChange('menu')
  return { ...menu, id }
}

export async function deleteMenu(weekStart: string) {
  if (!supabase) {
    const all = demoGet<Record<string, Menu>>(DEMO_MENUS, {})
    delete all[weekStart]
    return demoSet(DEMO_MENUS, all)
  }
  const { error } = await supabase.from('menus').delete().eq('week_start', weekStart)
  if (error) throw new Error(error.message)
  notifyChange('menu')
}

/** Ce qui a été servi avant cette semaine : recettes des 4 dernières semaines, et gâteaux. */
export async function loadHistory(weekStart: string): Promise<MenuHistory> {
  let menus: Menu[]
  if (!supabase) {
    menus = Object.values(demoGet<Record<string, Menu>>(DEMO_MENUS, {}))
  } else {
    const { data, error } = await supabase.from('menus').select('*, menu_days(*)').lt('week_start', weekStart).order('week_start', { ascending: false }).limit(26)
    if (error) throw new Error(error.message)
    menus = (data as MenuRow[]).map(rowToMenu)
  }
  return historyFrom(menus, weekStart)
}

/** Historique utile à la génération : recettes récentes (et il y a combien de semaines), gâteaux, dimanche précédent. */
export function historyFrom(menus: Menu[], weekStart: string): MenuHistory {
  const past = menus.filter((m) => m.week_start < weekStart).sort((a, b) => b.week_start.localeCompare(a.week_start))
  const from = addDays(weekStart, -28)
  const recentRecipeIds = new Set<string>()
  for (const m of past) if (m.week_start >= from) for (const d of m.days) if (d.recipe_id && !d.skipped) recentRecipeIds.add(d.recipe_id)
  const pastCakeIds = past.map((m) => m.cake_recipe_id).filter(Boolean) as string[]
  // Semaines depuis le dernier passage de chaque recette (12 semaines au plus)
  const weeksAgo = new Map<string, number>()
  const [y, mo, da] = weekStart.split('-').map(Number)
  const start = Date.UTC(y, mo - 1, da)
  for (const m of past) {
    const [y2, m2, d2] = m.week_start.split('-').map(Number)
    const w = Math.round((start - Date.UTC(y2, m2 - 1, d2)) / (7 * 86400000))
    if (w < 1 || w > 12) continue
    for (const d of m.days) if (d.recipe_id && !d.skipped && !weeksAgo.has(d.recipe_id)) weeksAgo.set(d.recipe_id, w)
  }
  const prevWeek = past.find((m) => m.week_start === addDays(weekStart, -7))
  const previousSunday = prevWeek?.days.find((d) => d.day === addDays(weekStart, -1)) ?? null
  return { recentRecipeIds, pastCakeIds, weeksAgo, previousSunday }
}

// ---------------------------------------------------------------------------
// Étape 5 : liste de courses et tickets
// ---------------------------------------------------------------------------

const DEMO_SHOPPING = 'cook4me-demo-shopping'
const DEMO_RECEIPTS = 'cook4me-demo-receipts'

export interface Receipt { menu_id: string | null; estimated: number; actual: number; created_at: string }

const rowToItem = (r: ShoppingItem): ShoppingItem => ({ ...r, quantity: num(r.quantity), packs: num(r.packs), estimated_cost: num(r.estimated_cost), aisle: r.aisle ?? 'Divers' })

export async function loadShopping(menuId: string): Promise<ShoppingItem[]> {
  if (!supabase) return demoGet<Record<string, ShoppingItem[]>>(DEMO_SHOPPING, {})[menuId] ?? []
  const { data, error } = await supabase.from('shopping_items').select('*').eq('menu_id', menuId).order('created_at')
  if (error) throw new Error(error.message)
  return (data as ShoppingItem[]).map(rowToItem)
}

/** Remplace toute la liste d'un menu (génération ou mise à jour). */
export async function replaceShopping(menuId: string, items: ShoppingItem[]): Promise<ShoppingItem[]> {
  const rows = items.map(({ id: _id, ...i }) => ({ ...i, menu_id: menuId }))
  if (!supabase) {
    const all = demoGet<Record<string, ShoppingItem[]>>(DEMO_SHOPPING, {})
    all[menuId] = rows.map((r) => ({ ...r, id: crypto.randomUUID() }))
    demoSet(DEMO_SHOPPING, all)
    return all[menuId]
  }
  const del = await supabase.from('shopping_items').delete().eq('menu_id', menuId)
  if (del.error) throw new Error(del.error.message)
  if (!rows.length) { notifyChange('shopping'); return [] }
  const { data, error } = await supabase.from('shopping_items').insert(rows).select('*')
  if (error) throw new Error(error.message)
  notifyChange('shopping')
  return (data as ShoppingItem[]).map(rowToItem)
}

export async function addShoppingItem(menuId: string, item: ShoppingItem): Promise<ShoppingItem> {
  if (!supabase) {
    const all = demoGet<Record<string, ShoppingItem[]>>(DEMO_SHOPPING, {})
    const saved = { ...item, menu_id: menuId, id: crypto.randomUUID() }
    all[menuId] = [...(all[menuId] ?? []), saved]
    demoSet(DEMO_SHOPPING, all)
    return saved
  }
  const { id: _id, ...row } = item
  const { data, error } = await supabase.from('shopping_items').insert({ ...row, menu_id: menuId }).select('*').single()
  if (error) throw new Error(error.message)
  notifyChange('shopping')
  return rowToItem(data as ShoppingItem)
}

export async function updateShoppingItem(menuId: string, id: string, patch: Partial<ShoppingItem>) {
  if (!supabase) {
    const all = demoGet<Record<string, ShoppingItem[]>>(DEMO_SHOPPING, {})
    all[menuId] = (all[menuId] ?? []).map((i) => (i.id === id ? { ...i, ...patch } : i))
    return demoSet(DEMO_SHOPPING, all)
  }
  const { error } = await supabase.from('shopping_items').update(patch).eq('id', id)
  if (error) throw new Error(error.message)
  notifyChange('shopping')
}

export async function deleteShoppingItem(menuId: string, id: string) {
  if (!supabase) {
    const all = demoGet<Record<string, ShoppingItem[]>>(DEMO_SHOPPING, {})
    all[menuId] = (all[menuId] ?? []).filter((i) => i.id !== id)
    return demoSet(DEMO_SHOPPING, all)
  }
  const { error } = await supabase.from('shopping_items').delete().eq('id', id)
  if (error) throw new Error(error.message)
  notifyChange('shopping')
}

/** Derniers tickets, du plus récent au plus ancien. */
export async function loadReceipts(limit = 8): Promise<Receipt[]> {
  if (!supabase) return demoGet<Receipt[]>(DEMO_RECEIPTS, []).slice(0, limit)
  const { data, error } = await supabase.from('receipts').select('*').order('created_at', { ascending: false }).limit(limit)
  if (error) throw new Error(error.message)
  return (data as Receipt[]).map((r) => ({ ...r, estimated: Number(r.estimated), actual: Number(r.actual) }))
}

/** Enregistre le ticket et marque les courses comme faites. */
export async function finishShopping(menu: Menu, receipt: { estimated: number; actual: number } | null): Promise<void> {
  if (!supabase) {
    if (receipt) demoSet(DEMO_RECEIPTS, [{ menu_id: menu.id ?? null, ...receipt, created_at: new Date().toISOString() }, ...demoGet<Receipt[]>(DEMO_RECEIPTS, [])])
    const all = demoGet<Record<string, Menu>>(DEMO_MENUS, {})
    if (all[menu.week_start]) all[menu.week_start] = { ...all[menu.week_start], status: 'termine', receipt_amount: receipt?.actual ?? null }
    return demoSet(DEMO_MENUS, all)
  }
  if (receipt) {
    const r = await supabase.from('receipts').insert({ menu_id: menu.id, estimated: receipt.estimated, actual: receipt.actual })
    if (r.error) throw new Error(r.error.message)
  }
  const { error } = await supabase.from('menus').update({ status: 'termine', receipt_amount: receipt?.actual ?? null }).eq('id', menu.id)
  if (error) throw new Error(error.message)
  notifyChange('menu')
  notifyChange('shopping')
}
