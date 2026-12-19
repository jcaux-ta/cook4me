import { beforeEach, describe, expect, it, vi } from 'vitest'
import type { Menu, MenuDay } from '../src/lib/menu'

// Faux Supabase en mémoire, avec un petit délai par requête comme sur le réseau :
// de quoi relire le menu pendant qu'il s'enregistre (retour sur le menu depuis une fiche).
type Row = Record<string, unknown>
const db: { menus: Row[]; menu_days: Row[] } = { menus: [], menu_days: [] }
let failInsert = false
const tick = () => new Promise((r) => setTimeout(r, 5))

function query(table: 'menus' | 'menu_days') {
  let op: 'select' | 'upsert' | 'insert' | 'delete' = 'select'
  let payload: Row[] = []
  let conflict: string[] = []
  const filters: ((r: Row) => boolean)[] = []
  let single = false
  const q = {
    select() { return q },
    upsert(p: Row | Row[], o?: { onConflict?: string }) { op = 'upsert'; payload = Array.isArray(p) ? p : [p]; conflict = (o?.onConflict ?? '').split(','); return q },
    insert(p: Row | Row[]) { op = 'insert'; payload = Array.isArray(p) ? p : [p]; return q },
    delete() { op = 'delete'; return q },
    eq(k: string, v: unknown) { filters.push((r) => r[k] === v); return q },
    lt(k: string, v: string) { filters.push((r) => String(r[k]) < v); return q },
    not(k: string, _op: string, v: string) { const list = v.replace(/^\(|\)$/g, '').split(',').map((s) => s.replace(/"/g, '')); filters.push((r) => !list.includes(String(r[k]))); return q },
    order() { return q },
    limit() { return q },
    single() { single = true; return q },
    maybeSingle() { single = true; return q },
    then(res: (v: { data: unknown; error: { message: string } | null }) => void, rej?: (e: unknown) => void) {
      return tick().then(() => {
        const rows = db[table]
        const match = (r: Row) => filters.every((f) => f(r))
        if (op === 'delete') { db[table] = rows.filter((r) => !match(r)); return { data: null, error: null } }
        if (op === 'insert' || op === 'upsert') {
          if (table === 'menu_days' && failInsert) return { data: null, error: { message: 'réseau coupé' } }
          const out: Row[] = []
          for (const p of payload) {
            const keys = conflict.filter((k) => k && k !== 'household_id')
            const cur = op === 'upsert' && keys.length ? rows.find((r) => keys.every((k) => r[k] === p[k])) : undefined
            if (cur) { Object.assign(cur, p); out.push(cur) } else { const n = { id: crypto.randomUUID(), ...p }; rows.push(n); out.push(n) }
          }
          return { data: single ? out[0] : out, error: null }
        }
        const found = rows.filter(match).map((r) => (table === 'menus' ? { ...r, menu_days: db.menu_days.filter((d) => d.menu_id === r.id) } : r))
        return { data: single ? found[0] ?? null : found, error: null }
      }).then(res, rej)
    },
  }
  return q
}

vi.mock('@supabase/supabase-js', () => ({
  createClient: () => ({ from: (t: 'menus' | 'menu_days') => query(t), channel: () => null, removeChannel() {} }),
}))

const store = await import('../src/lib/store')

const day = (d: string, recipe: string): MenuDay => ({ day: d, recipe_id: recipe, servings: 4, guests: 0, include_leftovers: true, locked: false })
const week = (recipe: string): Menu => ({
  week_start: '2026-12-21', cake_recipe_id: null, no_cake: false, cake_servings: null, status: 'brouillon',
  days: ['21', '22', '23', '24', '25', '26', '27'].map((n) => day(`2026-12-${n}`, recipe)),
})

describe('enregistrement du menu', () => {
  beforeEach(() => { db.menus = []; db.menu_days = []; failInsert = false })

  it('relu pendant un enregistrement (retour depuis une fiche), le menu garde ses 7 jours', async () => {
    await store.saveMenu(week('a'))
    const saving = store.saveMenu({ ...week('b'), days: week('b').days.map((d, i) => (i === 0 ? { ...d, locked: true } : d)) })
    // On revient sur le menu au milieu de l'enregistrement
    await tick(); await tick()
    const seen = await store.loadMenu('2026-12-21')
    await saving
    expect(seen?.days).toHaveLength(7)
    expect(seen?.days[0].recipe_id).toBe('b') // et c'est la version qu'on vient de modifier
  })

  it('une coupure réseau pendant l’enregistrement n’efface pas les jours', async () => {
    await store.saveMenu(week('a'))
    failInsert = true
    await expect(store.saveMenu(week('b'))).rejects.toThrow()
    failInsert = false
    const m = await store.loadMenu('2026-12-21')
    expect(m?.days).toHaveLength(7)
  })

  it('un soir « on mange dehors » peut être annulé', async () => {
    const m = week('a')
    await store.saveMenu({ ...m, days: m.days.map((d, i) => (i === 2 ? { ...d, skipped: true } : d)) })
    expect((await store.loadMenu('2026-12-21'))?.days[2].skipped).toBe(true)
    await store.saveMenu(m)
    expect((await store.loadMenu('2026-12-21'))?.days[2].skipped).toBeUndefined()
  })
})
