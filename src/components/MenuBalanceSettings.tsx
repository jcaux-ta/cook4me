import { useData } from '../data/DataContext'
import { CATEGORY_LABEL } from '../lib/meta'
import type { Category } from '../lib/types'

const CATS: Category[] = ['viande', 'poisson', 'vegetarien']
const TIME_OPTIONS = [0, 20, 30, 40, 45, 60]

/** Réglage « Équilibre des menus » : plats par catégorie et temps de cuisine en semaine. */
export function MenuBalanceSettings() {
  const { settings, saveSetting } = useData()
  const mix = settings.menu_mix
  const total = CATS.reduce((s, c) => s + (mix[c] ?? 0), 0)
  const change = (c: Category, d: number) => saveSetting('menu_mix', { ...mix, [c]: Math.max(0, Math.min(7, (mix[c] ?? 0) + d)) })
  return (
    <section>
      <h2>Équilibre des menus</h2>
      <p className="muted small">Plats par semaine. Le menu suit aussi les repères du PNNS : poisson 2 fois par semaine dont 1 gras, légumes secs 2 fois, viande rouge et charcuterie limitées, féculents complets.</p>
      <ul className="mix">
        {CATS.map((c) => (
          <li key={c}>
            <span className={`tag cat-${c}`}>{CATEGORY_LABEL[c]}</span>
            <span className="portions">
              <button className="round small" aria-label={`Un plat ${CATEGORY_LABEL[c].toLowerCase()} de moins`} disabled={(mix[c] ?? 0) <= 0} onClick={() => change(c, -1)}>−</button>
              <b>{mix[c] ?? 0}</b>
              <button className="round small" aria-label={`Un plat ${CATEGORY_LABEL[c].toLowerCase()} de plus`} disabled={(mix[c] ?? 0) >= 7} onClick={() => change(c, 1)}>+</button>
            </span>
          </li>
        ))}
      </ul>
      {total !== 7 && <p className="small warn">{total} plats pour 7 jours : la répartition est ramenée à 7 en gardant ces proportions.</p>}
      <label>Temps en cuisine du lundi au vendredi
        <select value={settings.weekday_max_minutes} onChange={(e) => saveSetting('weekday_max_minutes', Number(e.target.value))}>
          {TIME_OPTIONS.map((m) => <option key={m} value={m}>{m ? `${m} min au plus (préparation + cuisson)` : 'Sans limite'}</option>)}
        </select>
      </label>
    </section>
  )
}
