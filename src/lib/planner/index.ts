import type { Recipe } from '../types'
import type { Needs } from '../needs'
import { buildModel, type PlanInput } from './model'
import { evaluate, weekCost, type Breakdown } from './objective'
import { optimizeWeek, pickForDay, polishWeek, reoptimize, type SlotKind } from './search'

export { buildModel, isEligible, isMenuCandidate, type PlanInput, type PlanOptions } from './model'
export { evaluate, weekCost as estimateWeekCost, WEIGHTS, type Breakdown, type Weights } from './objective'
export { DEFAULT_MIX, TARGETS, type CategoryMix } from './targets'

export interface PlanResult {
  /** recette de chaque jour (null : aucune recette possible) */
  ids: (string | null)[]
  /** jours où une recette épinglée a été placée */
  pinnedDays: number[]
  /** recettes épinglées écartées (aliment évité, appareil manquant) */
  rejectedPins: { recipe: Recipe; reason: string }[]
  /** note de la semaine et son détail (plus bas = mieux) */
  score: number
  breakdown: Breakdown
  /** coût estimé par l'algorithme (€) */
  estimatedCost: number
  evaluations: number
  needs: Needs
  household: number
}

/**
 * Compose la semaine (ou un seul jour si `onlyDay` est donné).
 * `exactCost` calcule le coût réel d'une proposition (paquets, arrondis des quantités, gâteau) :
 * si elle dépasse le plafond alors que l'estimation passait, on resserre et on recommence.
 */
export function planWeek(input: PlanInput, exactCost?: (ids: (string | null)[]) => number): PlanResult {
  const built = buildModel(input)
  const m = built.model
  const o = input.options
  const rand = o.random ?? Math.random
  const n = input.days.length
  // Repas sauté : jour vide et figé (ni plat, ni restes pour le lendemain midi)
  const current = input.days.map((d) => (d.recipe_id && !d.skipped ? built.index.get(d.recipe_id) ?? -1 : -1))
  const skipped = input.days.map((d) => !!d.skipped)
  const toIds = (w: Int32Array) => Array.from(w, (k) => (k >= 0 ? m.feats[k].id : null))
  let evaluations = 0
  // « Autre » : on écarte la recette actuelle et celles déjà proposées pour ce jour ;
  // quand on a tout vu, on repart de zéro (seule la recette actuelle est écartée).
  const pickDay = (w: Int32Array, day: number): number => {
    const seen = [current[day], ...(o.proposed ?? []).map((id) => built.index.get(id) ?? -1)].filter((k) => k >= 0)
    const c = pickForDay(m, w, day, rand, new Set(seen), seen)
    return c >= 0 || seen.length <= 1 ? c : pickForDay(m, w, day, rand, new Set(seen.slice(0, 1)))
  }

  let week: Int32Array
  let kind: SlotKind[]
  if (input.onlyDay !== undefined) {
    const day = input.onlyDay
    week = Int32Array.from(current)
    kind = current.map((_, i) => (i === day ? 0 : 2))
    week[day] = -1
    const c = pickDay(week, day)
    week[day] = c >= 0 ? c : current[day]
    evaluations += m.candidates.length
  } else {
    const locked = new Int32Array(n).fill(-1)
    input.days.forEach((d, i) => { if (d.locked && current[i] >= 0) locked[i] = current[i] })
    const pinned = built.pinned.filter((p) => !locked.includes(p))
    const res = optimizeWeek({ model: m, locked, skipped, pinned, rand, effort: o.effort })
    week = res.week
    kind = res.kind
    evaluations += res.evaluations
  }

  // Coût réel au-dessus du plafond : on resserre le plafond de l'algorithme de l'écart constaté.
  if (exactCost && kind.some((k) => k === 0) && !(input.onlyDay !== undefined && skipped[input.onlyDay])) {
    let best = { week: Int32Array.from(week), kind: [...kind], exact: exactCost(toIds(week)) }
    for (let t = 0; t < 4 && best.exact > o.budgetCap + 1e-6; t++) {
      m.budgetCap -= Math.max(0.5, best.exact - o.budgetCap)
      const w = Int32Array.from(best.week)
      const k = [...best.kind]
      if (input.onlyDay !== undefined) {
        const day = input.onlyDay
        w[day] = -1
        const c = pickDay(w, day)
        if (c < 0) break
        w[day] = c
      } else {
        // Les repères du bilan pèsent lourd : la recherche peut rester coincée sur une semaine équilibrée
        // mais trop chère. On les allège le temps de repasser sous le plafond, puis la finition rétablit
        // tout ce que le plafond permet.
        const W = m.W
        m.W = { ...W, repereMissed: W.repereMissed / 10 }
        evaluations += reoptimize(m, w, k, rand, o.effort).evaluations
        m.W = W
        const counter = { n: 0 }
        polishWeek(m, w, k, counter)
        evaluations += counter.n
      }
      const exact = exactCost(toIds(w))
      if (exact < best.exact) best = { week: w, kind: k, exact }
    }
    m.budgetCap = o.budgetCap
    week = best.week
    kind = best.kind
  }

  const breakdown: Breakdown = {}
  const score = evaluate(m, week, breakdown)
  return {
    ids: toIds(week),
    pinnedDays: kind.map((k, i) => (k === 1 ? i : -1)).filter((i) => i >= 0),
    rejectedPins: built.pinnedRejected,
    score,
    breakdown,
    estimatedCost: weekCost(m, week).cost,
    evaluations,
    needs: built.needs,
    household: built.household,
  }
}
