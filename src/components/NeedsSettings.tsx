import { useEffect, useState } from 'react'
import { useData } from '../data/DataContext'
import {
  ACTIVITY_LEVELS, DEFAULT_MENU_SHARE, KCAL_MAX, KCAL_MIN, MENU_SHARE_OPTIONS, estimateKcal, householdNeeds, personShares, type Person,
} from '../lib/needs'

const fmt = (n: number) => Math.round(n).toLocaleString('fr-FR')
const share = (n: number) => n.toLocaleString('fr-FR', { maximumFractionDigits: 2 })

/** Réglage « Nos besoins » : kcal par jour de chaque personne, part du déjeuner + dîner, portions ajustées. */
export function NeedsSettings() {
  const { settings, saveSetting } = useData()
  const [people, setPeople] = useState<Person[]>(settings.people)
  const [open, setOpen] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)
  useEffect(() => setPeople(settings.people), [settings.people])

  const save = async (list: Person[]) => {
    setPeople(list)
    const bad = list.find((p) => !(p.kcal >= KCAL_MIN && p.kcal <= KCAL_MAX))
    if (bad) { setError(`Indiquez entre ${fmt(KCAL_MIN)} et ${fmt(KCAL_MAX)} kcal par jour.`); return }
    setError(null)
    await saveSetting('people', list.map((p, i) => ({ ...p, name: p.name.trim() || `Personne ${i + 1}` })))
  }
  const update = (i: number, patch: Partial<Person>) => setPeople((l) => l.map((p, k) => (k === i ? { ...p, ...patch } : p)))
  const add = () => {
    const list = [...people, { name: `Personne ${people.length + 1}`, kcal: 2000 }]
    save(list)
    setOpen(list.length - 1)
  }
  const remove = (i: number) => { save(people.filter((_, k) => k !== i)); setOpen(null) }

  const needs = householdNeeds(settings.people, settings.menu_share, settings.adjust_portions)
  const parts = personShares(needs)

  return (
    <section>
      <h2>Nos besoins</h2>
      <p className="muted small">
        Indiquez les besoins de chaque personne sur la journée : le menu ajuste les quantités des recettes pour que chacun ait
        ses kcal, au plus juste, et vise l’équilibre recommandé (protéines, fibres, légumes, poisson, légumes secs…).
      </p>
      {people.length === 0 ? (
        <p className="small">Pas encore réglé : les recettes gardent les quantités de la fiche (2 personnes).</p>
      ) : (
        <ul className="people">
          {people.map((p, i) => (
            <li key={i} className="person">
              <div className="person-row">
                <input aria-label="Prénom" value={p.name} placeholder={`Personne ${i + 1}`}
                  onChange={(e) => update(i, { name: e.target.value })} onBlur={() => save(people)} />
                <label className="kcal-input">
                  <input inputMode="numeric" aria-label={`Besoins de ${p.name || `la personne ${i + 1}`} en kcal par jour`}
                    value={Number.isFinite(p.kcal) ? p.kcal : ''}
                    onChange={(e) => update(i, { kcal: Number(e.target.value.replace(/\D/g, '')) })} onBlur={() => save(people)} />
                  <span>kcal/jour</span>
                </label>
                <button className="link small" aria-expanded={open === i} onClick={() => setOpen(open === i ? null : i)}>Estimer</button>
                <button className="link small danger" aria-label={`Retirer ${p.name}`} onClick={() => remove(i)}>✕</button>
              </div>
              {open === i && <Estimator person={p} onUse={(patch) => { const list = people.map((x, k) => (k === i ? { ...x, ...patch } : x)); save(list); setOpen(null) }} />}
            </li>
          ))}
        </ul>
      )}
      {error && <p className="error small">{error}</p>}
      <button className="btn ghost small" onClick={add}>+ Ajouter une personne</button>

      {people.length > 0 && (
        <div className="form needs-options">
          <label>Le déjeuner et le dîner du menu représentent
            <select value={settings.menu_share} onChange={(e) => saveSetting('menu_share', Number(e.target.value))}>
              {MENU_SHARE_OPTIONS.map((v) => (
                <option key={v} value={v}>{Math.round(v * 100)} % de la journée{v === DEFAULT_MENU_SHARE ? ' (habituel)' : ''}</option>
              ))}
            </select>
          </label>
          <p className="muted small">Le reste : petit-déjeuner, goûter et part de gâteau.</p>
          <label className="row-check">
            <input type="checkbox" checked={settings.adjust_portions} onChange={(e) => saveSetting('adjust_portions', e.target.checked)} />
            Ajuster les quantités des recettes à nos besoins
          </label>
          {needs.average !== null && (
            <p className="small">
              Chaque repas vise {needs.people.map((p, i) => `${p.name} ${fmt(needs.perMeal[i])} kcal`).join(', ')}.
              {needs.adjust && needs.people.length > 1 && <> Les quantités sont calculées pour une assiette moyenne de {fmt(needs.average)} kcal ; chacun se sert sa part ({needs.people.map((p, i) => `${p.name} ${share(parts[i])}`).join(', ')}).</>}
              {needs.adjust && needs.people.length === 1 && <> Les quantités sont calculées pour {fmt(needs.average)} kcal par assiette.</>}
            </p>
          )}
        </div>
      )}
    </section>
  )
}

function Estimator({ person, onUse }: { person: Person; onUse: (p: Partial<Person>) => void }) {
  const [sex, setSex] = useState<Person['sex']>(person.sex)
  const [age, setAge] = useState(person.age ? String(person.age) : '')
  const [height, setHeight] = useState(person.height ? String(person.height) : '')
  const [weight, setWeight] = useState(person.weight ? String(person.weight) : '')
  const [activity, setActivity] = useState(person.activity ?? 1.6)
  const data = { sex, age: Number(age), height: Number(height), weight: Number(weight.replace(',', '.')), activity }
  const kcal = estimateKcal(data)
  return (
    <div className="estimator">
      <div className="segmented" role="group" aria-label="Sexe">
        <button className={sex === 'f' ? 'on' : ''} onClick={() => setSex('f')}>Femme</button>
        <button className={sex === 'h' ? 'on' : ''} onClick={() => setSex('h')}>Homme</button>
      </div>
      <div className="grid3">
        <label>Âge<input inputMode="numeric" value={age} onChange={(e) => setAge(e.target.value.replace(/\D/g, ''))} placeholder="ans" /></label>
        <label>Taille<input inputMode="numeric" value={height} onChange={(e) => setHeight(e.target.value.replace(/\D/g, ''))} placeholder="cm" /></label>
        <label>Poids<input inputMode="decimal" value={weight} onChange={(e) => setWeight(e.target.value.replace(/[^\d,.]/g, ''))} placeholder="kg" /></label>
      </div>
      <label>Activité
        <select value={activity} onChange={(e) => setActivity(Number(e.target.value))}>
          {ACTIVITY_LEVELS.map((a) => <option key={a.value} value={a.value}>{a.label} : {a.hint}</option>)}
        </select>
      </label>
      {kcal ? (
        <p className="estimate">
          Besoins estimés : <strong>{fmt(kcal)} kcal par jour</strong>
          <button className="btn small" onClick={() => onUse({ kcal, ...data })}>Utiliser</button>
        </p>
      ) : <p className="muted small">Renseignez le sexe, l’âge, la taille et le poids.</p>}
      <p className="muted small">
        Métabolisme de base (formule de Mifflin-St Jeor) multiplié par le niveau d’activité (valeurs de l’EFSA). C’est une
        estimation pour un poids stable : ajustez selon l’appétit, ou l’avis d’un professionnel de santé si vous suivez un régime.
      </p>
    </div>
  )
}
