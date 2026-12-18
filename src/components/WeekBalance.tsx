import type { Ingredient } from '../lib/types'
import type { MenuReport } from '../lib/planner/report'
import { TARGETS } from '../lib/planner/targets'
import { FLAVORS } from '../lib/flavors'
import { PROTEIN_CLASS_LABEL, speciesLabel } from '../lib/planner/features'

const fmt = (n: number) => Math.round(n).toLocaleString('fr-FR')
const ICON = { ok: '✓', warn: '⚠️', info: 'ℹ️' } as const

/** Carte « Équilibre de la semaine » : kcal par personne, macronutriments, repères du PNNS, diversité. */
export function WeekBalance({ report, ingredients }: { report: MenuReport; ingredients: Map<string, Ingredient> }) {
  if (!report.week.meals) return null
  const checks = report.checks.filter((c) => c.status !== 'info')
  const ok = checks.filter((c) => c.status === 'ok').length
  const s = report.week.shares
  const d = report.diversity
  const uniq = <T,>(xs: T[]) => [...new Set(xs)]
  return (
    <details className="balance">
      <summary>
        <span>🥗 Équilibre de la semaine</span>
        <span className={ok === checks.length ? 'ok' : 'warn'}>{ok}/{checks.length} repères</span>
      </summary>

      {report.configured && (
        <ul className="people-kcal">
          {report.people.map((p) => (
            <li key={p.name}>
              <span>{p.name}</span>
              <span>
                <strong>{p.average !== null ? fmt(p.average) : '–'}</strong> / {fmt(p.target)} kcal par jour
                {p.deviation !== null && <small className={Math.abs(p.deviation) <= 0.03 ? 'ok' : 'warn'}> ({p.deviation >= 0 ? '+' : ''}{(p.deviation * 100).toFixed(1).replace('.', ',')} %)</small>}
              </span>
            </li>
          ))}
        </ul>
      )}

      <div className="macro-bar" aria-label={`Protéines ${Math.round(s.protein)} %, glucides ${Math.round(s.carbs)} %, lipides ${Math.round(s.fat)} %`}>
        <span className="p" style={{ width: `${s.protein}%` }}>P {Math.round(s.protein)} %</span>
        <span className="g" style={{ width: `${s.carbs}%` }}>G {Math.round(s.carbs)} %</span>
        <span className="l" style={{ width: `${s.fat}%` }}>L {Math.round(s.fat)} %</span>
      </div>
      <p className="muted small">
        Par repas : {fmt(report.week.kcalPerMeal)} kcal · {fmt(report.week.proteinPerMeal)} g de protéines · {report.week.fiberPerMeal.toFixed(1).replace('.', ',')} g de fibres · {fmt(report.week.vegPerMeal)} g de légumes.
        Repères : protéines {TARGETS.macros.protein.join(' à ')} %, glucides {TARGETS.macros.carbs.join(' à ')} %, lipides {TARGETS.macros.fat.join(' à ')} %.
      </p>

      <ul className="check-list">
        {report.checks.map((c) => (
          <li key={c.id} className={c.status}>
            <span className="icon" aria-hidden>{ICON[c.status]}</span>
            <span><b>{c.label}</b><br /><small>{c.detail}</small></span>
          </li>
        ))}
      </ul>

      <h3>Diversité</h3>
      <p className="small"><b>{d.plants.length} végétaux différents</b> : {d.plants.map((x) => speciesLabel(x, ingredients)).join(', ')}.</p>
      <p className="small"><b>Protéines</b> : {uniq(d.proteins).map((x) => speciesLabel(x, ingredients)).join(', ') || '–'}
        {d.proteinClasses.length > 0 && <span className="muted"> ({uniq(d.proteinClasses).map((c) => PROTEIN_CLASS_LABEL[c]).join(', ')})</span>}.</p>
      <p className="small"><b>Féculents</b> : {uniq(d.starches).join(', ') || '–'}.</p>
      <p className="small"><b>Cuisines</b> : {uniq(d.flavors).map((f) => `${FLAVORS[f].emoji} ${FLAVORS[f].label.toLowerCase()}`).join(', ')}.</p>

      <p className="muted small">
        Calculé sur les quantités de chaque jour (portions ajustées, arrondis compris) avec les valeurs nutritionnelles
        de la table Ciqual (ANSES). Repères : ANSES et PNNS (Santé publique France), pour le déjeuner et le dîner.
        {report.estimated.length > 0 && <> Valeurs estimées pour : {report.estimated.join(', ')}.</>}
      </p>
    </details>
  )
}
