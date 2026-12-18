import { useMemo, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { matchIngredient, normalize, parseRecipeText } from '../lib/parser'
import { EQUIPMENT, FAMILIES, STARCHES, SEASON_LABEL, CATEGORY_LABEL, detectEquipment, equipmentLabel, familyLabel } from '../lib/meta'
import { isDemo, uploadPhoto } from '../lib/store'
import type { Category, Ingredient, QtyUnit, Recipe, RecipeDraft, RecipeIngredient } from '../lib/types'
import { Illustration } from '../components/Illustration'
import { ProductInput, SuggestInput, resolveProduct, suggest } from '../components/ProductInput'

const FAMILY_OPTIONS = Object.entries(FAMILIES).filter(([k]) => k !== 'gateau').map(([k, v]) => ({ value: k, label: v.label, hint: v.emoji }))
const STARCH_OPTIONS = STARCHES.map((s) => ({ value: s, label: s }))

/** « Riz sauté » ou « riz-saute » → riz-saute ; un nom libre est gardé tel quel. */
function familyFromText(text: string): string | null {
  const t = normalize(text)
  if (!t) return null
  const hit = Object.entries(FAMILIES).find(([k, v]) => normalize(v.label) === t || normalize(k) === t)
  return hit ? hit[0] : text.trim().toLowerCase()
}

interface Row { text: string; ingredient_id: string | null; quantity: string; unit: QtyUnit; note: string }

const UNITS: [QtyUnit, string][] = [
  ['g', 'g'], ['ml', 'ml'], ['piece', 'pièce(s)'], ['cs', 'c. à soupe'], ['cc', 'c. à café'], ['pincee', 'pincée'], ['qs', 'selon le goût'],
]
const ALL_SEASONS = ['printemps', 'ete', 'automne', 'hiver']

function toRows(list: RecipeIngredient[], map: Map<string, Ingredient>): Row[] {
  return list.map((ri) => {
    const ing = ri.ingredient_id ? map.get(ri.ingredient_id) : undefined
    return {
      text: ing?.name ?? ri.name ?? '',
      ingredient_id: ing?.id ?? null,
      quantity: ri.quantity === null ? '' : String(ri.quantity).replace('.', ','),
      unit: (ri.unit ?? ing?.unit ?? 'piece') as QtyUnit,
      note: ri.note ?? '',
    }
  })
}

const emptyDraft = (kind: 'recette' | 'gateau'): RecipeDraft => ({
  kind, title: '', category: kind === 'gateau' ? null : 'vegetarien', family: kind === 'gateau' ? 'gateau' : null, starch: null,
  seasons: [...ALL_SEASONS], servings: kind === 'gateau' ? 8 : 4,
  prep_min: null, cook_min: null, rest_min: null, lunchbox: kind === 'recette', reheats: kind === 'recette', vessel: null, equipment: [], mold_size: null,
  steps: [], notes: null, image_url: null, source: null, ingredients: [],
})

export function RecipeEditPage({ kind: newKind = 'recette' }: { kind?: 'recette' | 'gateau' }) {
  const { id } = useParams()
  const nav = useNavigate()
  const { recipeById, ingredients, ingredientMap, saveRecipe } = useData()
  const existing = id ? recipeById.get(id) : undefined

  const [draft, setDraft] = useState<RecipeDraft>(() => (existing ? { ...existing } : emptyDraft(newKind)))
  const [rows, setRows] = useState<Row[]>(() => (existing ? toRows(existing.ingredients, ingredientMap) : []))
  const [stepsText, setStepsText] = useState(() => (existing ? existing.steps.join('\n') : ''))
  const [mode, setMode] = useState<'form' | 'paste'>(existing ? 'form' : 'paste')
  const [paste, setPaste] = useState('')
  const [info, setInfo] = useState<string | null>(null)
  const [saving, setSaving] = useState(false)
  const [error, setError] = useState<string | null>(null)
  const [uploading, setUploading] = useState(false)

  const resolve = (text: string) => resolveProduct(text, ingredients, matchIngredient)
  const [familyText, setFamilyText] = useState(() => (existing?.family ? familyLabel(existing.family) : ''))
  const familySuggestions = useMemo(() => suggest(familyText, FAMILY_OPTIONS), [familyText])
  const starchSuggestions = useMemo(() => suggest(draft.starch ?? '', STARCH_OPTIONS), [draft.starch])
  const detected = useMemo(() => detectEquipment(stepsText.split('\n')).filter((e) => !(draft.equipment ?? []).includes(e)), [stepsText, draft.equipment])
  const toggleEquipment = (id: string, on: boolean) => set('equipment', on ? [...(draft.equipment ?? []), id] : (draft.equipment ?? []).filter((x) => x !== id))
  const set = <K extends keyof RecipeDraft>(k: K, v: RecipeDraft[K]) => setDraft((d) => ({ ...d, [k]: v }))

  const isCake = draft.kind === 'gateau'
  const analyse = () => {
    const p = parseRecipeText(paste, ingredients, isCake ? null : 4)
    setDraft((d) => ({ ...d, title: p.title, prep_min: p.prep_min, cook_min: p.cook_min, rest_min: p.rest_min, source: paste,
      servings: isCake ? p.servingsFound ?? d.servings : d.servings,
      equipment: [...new Set([...(d.equipment ?? []), ...detectEquipment(p.steps)])],
      mold_size: isCake ? (paste.match(/moule[^\n]*?(\d{2}\s*(?:x|×)?\s*\d{0,2}\s*cm)/i)?.[1] ?? d.mold_size) : d.mold_size }))
    setRows(toRows(p.ingredients, ingredientMap))
    setStepsText(p.steps.join('\n'))
    const parts = []
    if (isCake) parts.push(p.servingsFound ? `Gâteau pour ${p.servingsFound} parts.` : 'Nombre de parts non trouvé : indique-le ci-dessous.')
    else parts.push(p.servingsFound ? (p.servingsFound === 4 ? 'Recette pour 4 portions.' : `Recette pour ${p.servingsFound}, ramenée à 4 portions.`) : 'Nombre de portions non trouvé : quantités gardées telles quelles, vérifie-les pour 4 portions.')
    parts.push(`${p.ingredients.length} ingrédient(s), ${p.steps.length} étape(s).`)
    if (p.unmatched.length) parts.push(`À vérifier (hors catalogue, sans prix) : ${p.unmatched.length}.`)
    setInfo(parts.join(' '))
    setMode('form')
  }

  const updateRow = (i: number, patch: Partial<Row>) => setRows((rs) => rs.map((r, k) => {
    if (k !== i) return r
    const next = { ...r, ...patch }
    if (patch.text !== undefined) {
      const ing = resolve(patch.text)
      next.ingredient_id = ing?.id ?? null
      if (ing && !r.ingredient_id && (r.unit === 'piece' || r.unit === 'g' || r.unit === 'ml')) next.unit = ing.unit
    }
    return next
  }))

  const onPhoto = async (f: File | undefined) => {
    if (!f) return
    setUploading(true)
    try { set('image_url', await uploadPhoto(f)) } catch (e) { setError(`Photo : ${e instanceof Error ? e.message : e}`) } finally { setUploading(false) }
  }

  const submit = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!draft.title.trim()) { setError('Il faut un titre.'); return }
    setSaving(true)
    setError(null)
    try {
      const ingredientsOut: RecipeIngredient[] = rows.filter((r) => r.text.trim()).map((r, position) => {
        let ing = r.ingredient_id ? ingredientMap.get(r.ingredient_id) : undefined
        if (!ing) ing = resolve(r.text)
        const q = r.quantity.trim() === '' ? null : Number(r.quantity.replace(',', '.'))
        return {
          position,
          ingredient_id: ing?.id ?? null,
          name: ing ? null : r.text.trim(),
          quantity: r.unit === 'qs' || q === null || Number.isNaN(q) ? null : q,
          unit: ing && r.unit === ing.unit ? null : r.unit,
          note: r.note.trim() || null,
        }
      })
      const saved: Recipe = await saveRecipe({
        ...draft,
        title: draft.title.trim(),
        steps: stepsText.split('\n').map((s) => s.trim()).filter(Boolean),
        ingredients: ingredientsOut,
      })
      nav(`/recette/${saved.id}`, { replace: true })
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e))
    } finally {
      setSaving(false)
    }
  }

  return (
    <div className="page edit">
      <header className="page-head">
        <h1>{existing ? 'Modifier la fiche' : isCake ? 'Nouveau gâteau' : 'Nouvelle recette'}</h1>
      </header>
      {existing && !existing.editable && <p className="warn small">Cette fiche vient d’un autre foyer : seul ce foyer peut la modifier. Vous pouvez y ajouter vos notes depuis la fiche.</p>}
      {!isDemo && !isCake && (!existing || existing.owner === 'mine') && <p className="muted small">🌍 Les plats que vous ajoutez sont partagés avec les autres foyers cook4me, sauf ceux qui évitent l’un des ingrédients. Vos notes restent privées.</p>}

      {!existing && (
        <div className="segmented">
          <button className={mode === 'paste' ? 'on' : ''} onClick={() => setMode('paste')}>Coller un texte</button>
          <button className={mode === 'form' ? 'on' : ''} onClick={() => setMode('form')}>Saisir à la main</button>
        </div>
      )}

      {mode === 'paste' && (
        <div className="paste">
          <p className="muted small">Colle une recette trouvée ailleurs (titre, ingrédients, étapes). L’app range les ingrédients, les relie au catalogue de prix et {isCake ? 'garde le nombre de parts' : 'ramène les quantités à 4 portions'}. Tu pourras tout vérifier avant d’enregistrer.</p>
          <textarea rows={14} value={paste} onChange={(e) => setPaste(e.target.value)}
            placeholder={'Gratin de courge\nPour 6 personnes\nIngrédients\n- 1,2 kg de butternut\n- 3 gousses d’ail\n- 150 g de comté râpé\nPréparation\n1. Préchauffer le four…'} />
          <button className="btn" disabled={!paste.trim()} onClick={analyse}>Analyser le texte</button>
        </div>
      )}

      {mode === 'form' && (
        <form onSubmit={submit} className="form">
          {info && <p className="note">{info}</p>}
          <label>Titre<input required value={draft.title} onChange={(e) => set('title', e.target.value)} /></label>

          <div className="photo-field">
            <Illustration recipe={{ ...draft, title: draft.title || 'Recette' } as Recipe} size="thumb" />
            <label className="btn ghost">
              {uploading ? 'Envoi…' : draft.image_url ? 'Changer la photo' : 'Ajouter une photo'}
              <input type="file" accept="image/*" hidden onChange={(e) => onPhoto(e.target.files?.[0])} />
            </label>
            {draft.image_url && <button type="button" className="link" onClick={() => set('image_url', null)}>Retirer</button>}
          </div>

          {isCake ? (
            <div className="grid2">
              <label>Nombre de parts<input type="number" min={1} value={draft.servings} onChange={(e) => set('servings', Number(e.target.value) || 8)} /></label>
              <label>Taille du moule<input value={draft.mold_size ?? ''} onChange={(e) => set('mold_size', e.target.value || null)} placeholder="24 cm" /></label>
              <label>Préparation (min)<input type="number" min={0} value={draft.prep_min ?? ''} onChange={(e) => set('prep_min', e.target.value ? Number(e.target.value) : null)} /></label>
              <label>Cuisson (min)<input type="number" min={0} value={draft.cook_min ?? ''} onChange={(e) => set('cook_min', e.target.value ? Number(e.target.value) : null)} /></label>
              <label>Repos (min)<input type="number" min={0} value={draft.rest_min ?? ''} onChange={(e) => set('rest_min', e.target.value ? Number(e.target.value) : null)} /></label>
            </div>
          ) : (<>
          <div className="grid2">
            <label>Catégorie
              <select value={draft.category ?? ''} onChange={(e) => set('category', e.target.value as Category)}>
                {(Object.keys(CATEGORY_LABEL) as Category[]).map((c) => <option key={c} value={c}>{CATEGORY_LABEL[c]}</option>)}
              </select>
            </label>
            <label>Famille du plat
              <SuggestInput value={familyText} showOnFocus suggestions={familySuggestions} placeholder="curry, gratin…"
                onChange={(t) => { setFamilyText(t); set('family', familyFromText(t)) }} />
            </label>
            <label>Féculent
              <SuggestInput value={draft.starch ?? ''} showOnFocus suggestions={starchSuggestions} placeholder="riz, pâtes…"
                onChange={(t) => set('starch', t.trim() ? t.trim().toLowerCase() : null)} />
            </label>
            <label>Portions de la fiche
              <input type="number" min={1} value={draft.servings} onChange={(e) => set('servings', Number(e.target.value) || 4)} />
            </label>
            <label>Préparation (min)<input type="number" min={0} value={draft.prep_min ?? ''} onChange={(e) => set('prep_min', e.target.value ? Number(e.target.value) : null)} /></label>
            <label>Cuisson (min)<input type="number" min={0} value={draft.cook_min ?? ''} onChange={(e) => set('cook_min', e.target.value ? Number(e.target.value) : null)} /></label>
            <label>Repos (min)<input type="number" min={0} value={draft.rest_min ?? ''} onChange={(e) => set('rest_min', e.target.value ? Number(e.target.value) : null)} /></label>
            <label>Plat ou moule<input value={draft.vessel ?? ''} onChange={(e) => set('vessel', e.target.value || null)} placeholder="plat à gratin 30 × 20 cm" /></label>
          </div>

          <div className="checks">
            <label><input type="checkbox" checked={draft.lunchbox} onChange={(e) => set('lunchbox', e.target.checked)} /> 🥡 Boîte à lunch</label>
            <label><input type="checkbox" checked={draft.reheats} onChange={(e) => set('reheats', e.target.checked)} /> ♨️ Se réchauffe bien</label>
          </div>
          <div className="checks">
            {ALL_SEASONS.map((s) => (
              <label key={s}><input type="checkbox" checked={draft.seasons.includes(s)}
                onChange={(e) => set('seasons', e.target.checked ? [...draft.seasons, s] : draft.seasons.filter((x) => x !== s))} /> {SEASON_LABEL[s]}</label>
            ))}
          </div>
          </>)}

          <h2>Appareils nécessaires <small className="muted">plaques et poêles inutiles à cocher</small></h2>
          <div className="checks equipment-checks">
            {EQUIPMENT.map((e) => (
              <label key={e.id}><input type="checkbox" checked={(draft.equipment ?? []).includes(e.id)} onChange={(x) => toggleEquipment(e.id, x.target.checked)} /> {e.emoji} {e.label}</label>
            ))}
          </div>
          {detected.length > 0 && (
            <p className="note small">Les étapes parlent de : {detected.map(equipmentLabel).join(', ')}.{' '}
              <button type="button" className="link" onClick={() => set('equipment', [...(draft.equipment ?? []), ...detected])}>Cocher</button></p>
          )}

          <h2>Ingrédients <small className="muted">pour {draft.servings} {isCake ? 'parts' : 'portions'}</small></h2>
          <div className="rows">
            {rows.map((r, i) => (
              <div className={`ing-row ${r.ingredient_id ? '' : 'unknown'}`} key={i}>
                <ProductInput value={r.text} catalogue={ingredients} placeholder="Ingrédient" onChange={(t) => updateRow(i, { text: t })} />
                <input inputMode="decimal" value={r.quantity} placeholder="Qté" disabled={r.unit === 'qs'} onChange={(e) => updateRow(i, { quantity: e.target.value })} />
                <select value={r.unit} onChange={(e) => updateRow(i, { unit: e.target.value as QtyUnit })}>
                  {UNITS.map(([u, l]) => <option key={u} value={u}>{l}</option>)}
                </select>
                <button type="button" className="link danger" aria-label="Retirer" onClick={() => setRows((rs) => rs.filter((_, k) => k !== i))}>✕</button>
                {!r.ingredient_id && r.text && <small className="warn">Hors catalogue : pas de prix</small>}
              </div>
            ))}
          </div>
          <button type="button" className="btn ghost" onClick={() => setRows((rs) => [...rs, { text: '', ingredient_id: null, quantity: '', unit: 'g', note: '' }])}>+ Ajouter un ingrédient</button>

          <h2>Étapes <small className="muted">une par ligne</small></h2>
          <textarea rows={8} value={stepsText} onChange={(e) => setStepsText(e.target.value)} />

          <h2>Nos notes</h2>
          <textarea rows={3} value={draft.notes ?? ''} onChange={(e) => set('notes', e.target.value || null)} placeholder="Ajouter du citron, doubler l’ail…" />

          {error && <p className="error">{error}</p>}
          <div className="actions sticky">
            <button type="button" className="btn ghost" onClick={() => nav(-1)}>Annuler</button>
            <button className="btn" disabled={saving}>{saving ? 'Enregistrement…' : 'Enregistrer'}</button>
          </div>
        </form>
      )}
    </div>
  )
}
