import { useEffect, useRef } from 'react'
import type { RealtimeChannel, SupabaseClient } from '@supabase/supabase-js'

// Synchronisation entre les deux téléphones.
// Après chaque enregistrement, l'app envoie un petit signal « ça a changé » sur un canal
// Supabase Realtime (broadcast : rien à régler dans la base). L'autre téléphone, s'il a l'app
// ouverte, relit aussitôt ce qui a bougé. En secours (réseau coupé, canal fermé par iOS),
// les pages relisent aussi en retour au premier plan et à intervalles réguliers.

export type Scope = 'menu' | 'shopping' | 'pantry' | 'recipes' | 'settings'
const ALL: Scope[] = ['menu', 'shopping', 'pantry', 'recipes', 'settings']

type Listener = (scope: Scope) => void
const listeners = new Set<Listener>()
let client: SupabaseClient | null = null
let channel: RealtimeChannel | null = null
let joinedOnce = false
/** foyer de la personne connectée : un canal par foyer */
let room: string | null = null

export function initLive(c: SupabaseClient | null) { client = c }

function emit(scope: Scope) { for (const l of listeners) l(scope) }

/** Branche le canal du foyer (connu après le premier chargement). */
export function setLiveRoom(householdId: string) {
  if (room === householdId) return
  room = householdId
  if (channel && client) { client.removeChannel(channel); channel = null; joinedOnce = false }
  ensureChannel()
}

function ensureChannel() {
  if (channel || !client || !room) return
  channel = client.channel(`cook4me-foyer-${room}`, { config: { broadcast: { self: false } } })
  channel.on('broadcast', { event: 'change' }, ({ payload }) => {
    const scope = (payload as { scope?: Scope } | undefined)?.scope
    if (scope && ALL.includes(scope)) emit(scope)
  })
  channel.subscribe((status) => {
    // Reconnexion après une mise en veille : on a pu rater des signaux, on relit tout.
    if (status === 'SUBSCRIBED') { if (joinedOnce) ALL.forEach(emit); joinedOnce = true }
  })
}

/** Prévient l'autre téléphone qu'une donnée a changé. Sans effet en mode démo. */
export function notifyChange(scope: Scope) {
  if (!client) return
  ensureChannel()
  channel?.send({ type: 'broadcast', event: 'change', payload: { scope } }).catch(() => {})
}

/** Appelle `cb` quand l'autre téléphone a modifié l'une des données `scopes`. */
export function onRemoteChange(scopes: Scope[], cb: () => void): () => void {
  ensureChannel()
  const l: Listener = (s) => { if (scopes.includes(s)) cb() }
  listeners.add(l)
  return () => { listeners.delete(l) }
}

/**
 * Relit en douceur : signal de l'autre téléphone, retour au premier plan,
 * et toutes les `everyMs` millisecondes tant que l'écran est affiché.
 */
export function useLiveRefresh(scopes: Scope[], refresh: () => void, everyMs = 20000) {
  const cb = useRef(refresh)
  cb.current = refresh
  const key = scopes.join(',')
  useEffect(() => {
    let timer: ReturnType<typeof setTimeout> | null = null
    // Plusieurs signaux d'affilée (menu puis courses) : une seule relecture.
    const run = () => { if (timer) clearTimeout(timer); timer = setTimeout(() => { timer = null; cb.current() }, 300) }
    const off = onRemoteChange(key.split(',') as Scope[], run)
    const onVisible = () => { if (document.visibilityState === 'visible') run() }
    document.addEventListener('visibilitychange', onVisible)
    const poll = everyMs > 0 ? setInterval(() => { if (document.visibilityState === 'visible') cb.current() }, everyMs) : null
    return () => {
      off()
      document.removeEventListener('visibilitychange', onVisible)
      if (poll) clearInterval(poll)
      if (timer) clearTimeout(timer)
    }
  }, [key, everyMs])
}
