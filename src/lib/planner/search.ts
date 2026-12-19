import { evaluate, type Model } from './objective'

// ---------------------------------------------------------------------------
// Recherche de la meilleure semaine
// ---------------------------------------------------------------------------
// 1. Construction : les recettes épinglées vont au jour où elles gênent le moins, puis chaque
//    jour libre reçoit la recette qui améliore le plus la note de la semaine (ordre des jours
//    tiré au hasard, avec une petite part de hasard dans le choix).
// 2. Recuit simulé : on remplace un plat ou on échange deux jours ; une moins bonne semaine est
//    parfois acceptée au début pour sortir des impasses, de moins en moins ensuite.
// 3. Finition : on essaie systématiquement chaque recette à chaque jour et chaque échange de
//    jours, jusqu'à ce que plus rien n'améliore la semaine.
// Plusieurs départs sont faits, chacun fini ; on garde la meilleure semaine.

/** 0 = jour libre, 1 = recette épinglée (peut changer de jour), 2 = jour verrouillé */
export type SlotKind = 0 | 1 | 2

export interface SearchSetup {
  model: Model
  /** recette imposée par jour (indice dans model.feats), -1 si le jour est libre */
  locked: Int32Array
  /** repas sautés : jours laissés vides */
  skipped?: boolean[]
  /** recettes épinglées à placer */
  pinned: number[]
  rand: () => number
  /** 1 = normal ; plus haut = plus d'itérations */
  effort?: number
}

export interface SearchResult {
  week: Int32Array
  kind: SlotKind[]
  score: number
  evaluations: number
}

export function optimizeWeek(s: SearchSetup): SearchResult {
  const m = s.model
  const effort = s.effort ?? 1
  const restarts = Math.max(1, Math.round(3 * effort))
  const iterations = Math.round((1200 + 6 * m.candidates.length) * effort)
  const ranked = [...m.candidates].sort((a, b) => m.staticCost[a] - m.staticCost[b])
  const counter = { n: 0 }
  let best: { week: Int32Array; kind: SlotKind[]; score: number } | null = null
  for (let r = 0; r < restarts; r++) {
    const { week, kind } = construct(m, s.locked, s.pinned, s.rand, counter, s.skipped)
    anneal(m, week, kind, ranked, s.rand, iterations, counter)
    // Finition de chaque départ : la meilleure semaine après recuit n'est pas toujours la meilleure après finition
    const score = polishWeek(m, week, kind, counter)
    if (!best || score < best.score) best = { week, kind, score }
  }
  return { week: best!.week, kind: best!.kind, score: best!.score, evaluations: counter.n }
}

/** Repart d'une semaine donnée : recuit court puis finition (après un changement de plafond). */
export function reoptimize(m: Model, week: Int32Array, kind: SlotKind[], rand: () => number, effort = 1): { score: number; evaluations: number } {
  const ranked = [...m.candidates].sort((a, b) => m.staticCost[a] - m.staticCost[b])
  const counter = { n: 0 }
  anneal(m, week, kind, ranked, rand, Math.round((600 + 3 * m.candidates.length) * effort), counter, 6)
  const score = polishWeek(m, week, kind, counter)
  return { score, evaluations: counter.n }
}

function inWeek(week: Int32Array, c: number): boolean {
  for (let i = 0; i < week.length; i++) if (week[i] === c) return true
  return false
}

function construct(m: Model, locked: Int32Array, pinned: number[], rand: () => number, counter: { n: number }, skipped?: boolean[]) {
  const n = locked.length
  const week = Int32Array.from(locked, (x, i) => (skipped?.[i] ? -1 : x))
  const kind: SlotKind[] = Array.from(locked, (x, i) => (x >= 0 || skipped?.[i] ? 2 : 0))
  // Recettes épinglées : au jour qui coûte le moins
  for (const p of shuffle([...pinned], rand)) {
    if (inWeek(week, p)) continue
    let bestDay = -1
    let bestV = Infinity
    for (let i = 0; i < n; i++) {
      if (kind[i] !== 0 || week[i] >= 0) continue
      week[i] = p
      const v = evaluate(m, week)
      counter.n++
      week[i] = -1
      if (v < bestV) { bestV = v; bestDay = i }
    }
    if (bestDay < 0) break
    week[bestDay] = p
    kind[bestDay] = 1
  }
  // Jours libres, dans un ordre tiré au hasard
  const order = shuffle([...Array(n).keys()].filter((i) => kind[i] === 0 && week[i] < 0), rand)
  for (const i of order) {
    const top: { v: number; c: number }[] = []
    for (const c of m.candidates) {
      if (inWeek(week, c)) continue
      week[i] = c
      const v = evaluate(m, week)
      counter.n++
      if (top.length < 3 || v < top[top.length - 1].v) {
        top.push({ v, c })
        top.sort((a, b) => a.v - b.v)
        if (top.length > 3) top.pop()
      }
    }
    if (!top.length) { week[i] = -1; continue }
    const x = rand()
    week[i] = (x < 0.6 || top.length === 1 ? top[0] : x < 0.85 || top.length === 2 ? top[1] : top[2]).c
  }
  return { week, kind }
}

function anneal(m: Model, week: Int32Array, kind: SlotKind[], ranked: number[], rand: () => number, iterations: number, counter: { n: number }, T0 = 15): number {
  const free = kind.map((k, i) => (k === 0 ? i : -1)).filter((i) => i >= 0)
  const movable = kind.map((k, i) => (k !== 2 ? i : -1)).filter((i) => i >= 0)
  if (!free.length && movable.length < 2) return evaluate(m, week)
  const top = Math.min(ranked.length, 80)
  let cur = evaluate(m, week)
  counter.n++
  let bestV = cur
  const best = Int32Array.from(week)
  const T1 = 0.3
  for (let it = 0; it < iterations; it++) {
    const T = T0 * Math.pow(T1 / T0, it / iterations)
    if (free.length && ranked.length && (movable.length < 2 || rand() < 0.75)) {
      // (les échanges déplacent les recettes épinglées : on regarde le type du jour au moment du tirage)
      const i = movable[Math.floor(rand() * movable.length)]
      if (kind[i] !== 0) continue
      const c = rand() < 0.6 ? ranked[Math.floor(rand() * top)] : ranked[Math.floor(rand() * ranked.length)]
      if (inWeek(week, c)) continue
      const old = week[i]
      week[i] = c
      const v = evaluate(m, week)
      counter.n++
      const d = v - cur
      if (d <= 0 || rand() < Math.exp(-d / T)) cur = v
      else week[i] = old
    } else {
      const a = movable[Math.floor(rand() * movable.length)]
      const b = movable[Math.floor(rand() * movable.length)]
      if (a === b) continue
      swap(week, kind, a, b)
      const v = evaluate(m, week)
      counter.n++
      const d = v - cur
      if (d <= 0 || rand() < Math.exp(-d / T)) cur = v
      else swap(week, kind, a, b)
    }
    if (cur < bestV - 1e-9) { bestV = cur; best.set(week) }
  }
  // On repart de la meilleure semaine vue (les jours épinglés suivent leur recette)
  const pinnedRecipes = new Set(kind.map((k, i) => (k === 1 ? week[i] : -1)).filter((x) => x >= 0))
  week.set(best)
  for (let i = 0; i < week.length; i++) if (kind[i] !== 2) kind[i] = pinnedRecipes.has(week[i]) ? 1 : 0
  return bestV
}

function swap(week: Int32Array, kind: SlotKind[], a: number, b: number) {
  const t = week[a]; week[a] = week[b]; week[b] = t
  const k = kind[a]; kind[a] = kind[b]; kind[b] = k
}

/** Améliore la semaine jour par jour (meilleure recette, meilleur échange) jusqu'à ne plus rien gagner. */
export function polishWeek(m: Model, week: Int32Array, kind: SlotKind[], counter = { n: 0 }): number {
  let cur = evaluate(m, week)
  counter.n++
  for (let pass = 0; pass < 8; pass++) {
    let improved = false
    for (let i = 0; i < week.length; i++) {
      if (kind[i] !== 0) continue
      const old = week[i]
      let bestC = old
      let bestV = cur
      for (const c of m.candidates) {
        if (c === old || inWeek(week, c)) continue
        week[i] = c
        const v = evaluate(m, week)
        counter.n++
        if (v < bestV - 1e-9) { bestV = v; bestC = c }
      }
      week[i] = bestC
      if (bestC !== old) { cur = bestV; improved = true }
    }
    for (let a = 0; a < week.length; a++) {
      for (let b = a + 1; b < week.length; b++) {
        if (kind[a] === 2 || kind[b] === 2) continue
        swap(week, kind, a, b)
        const v = evaluate(m, week)
        counter.n++
        if (v < cur - 1e-9) { cur = v; improved = true } else swap(week, kind, a, b)
      }
    }
    if (!improved) break
  }
  return cur
}

/**
 * Meilleure recette pour un jour, les autres jours étant fixés (bouton « Autre »).
 * `proposed` : recettes déjà montrées pour ce jour (la recette actuelle comprise). Elles ne
 * reviennent pas, et celles qui leur ressemblent (même protéine, même famille) reculent :
 * chaque appui propose vraiment autre chose plutôt que de tourner entre les 5 mêmes plats.
 * Tire parmi les 5 meilleures, en favorisant les mieux notées.
 */
export function pickForDay(m: Model, week: Int32Array, day: number, rand: () => number, exclude: Set<number>, proposed: number[] = []): number {
  const seen = proposed.filter((k) => k >= 0 && k < m.feats.length).map((k) => m.feats[k])
  const scored: { v: number; c: number }[] = []
  for (const c of m.candidates) {
    if (exclude.has(c) || inWeek(week, c)) continue
    week[day] = c
    const f = m.feats[c]
    let like = 0
    for (const s of seen) {
      if (f.mainProtein && f.mainProtein === s.mainProtein) like += SEEN_PROTEIN
      if (f.family === s.family) like += SEEN_FAMILY
    }
    scored.push({ v: evaluate(m, week) + Math.min(like, SEEN_CAP), c })
  }
  week[day] = -1
  if (!scored.length) return -1
  scored.sort((a, b) => a.v - b.v)
  const top = scored.slice(0, 5)
  const weights = top.map((x) => Math.exp(-(x.v - top[0].v) / 8))
  let x = rand() * weights.reduce((a, b) => a + b, 0)
  for (let k = 0; k < top.length; k++) { x -= weights[k]; if (x <= 0) return top[k].c }
  return top[0].c
}

/**
 * Recul d'une recette qui ressemble à un plat déjà proposé ce jour-là (voir `pickForDay`), à l'échelle
 * de la fonction objectif : un plat proche déjà vu pèse un peu plus que passer l'objectif de budget.
 * Le plafond du recul dépasse un repère du bilan : après plusieurs plats proches (le seul poisson gras
 * de la semaine, par exemple), « Autre » peut proposer tout autre chose, et le bilan le signale.
 */
const SEEN_PROTEIN = 80
const SEEN_FAMILY = 50
const SEEN_CAP = 400

function shuffle<T>(a: T[], rand: () => number): T[] {
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1))
    const t = a[i]; a[i] = a[j]; a[j] = t
  }
  return a
}
