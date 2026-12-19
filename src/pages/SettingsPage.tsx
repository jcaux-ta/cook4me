import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { isDemo, resetDemo, signOut, supabase } from '../lib/store'
import { EQUIPMENT, canMake } from '../lib/meta'
import { NeedsSettings } from '../components/NeedsSettings'
import { AvoidedFoodsSettings } from '../components/AvoidedFoodsSettings'
import { MenuBalanceSettings } from '../components/MenuBalanceSettings'

export function SettingsPage({ email }: { email: string | null }) {
  const { settings, saveSetting, recipes } = useData()
  const [msg, setMsg] = useState<string | null>(null)
  const num = (k: 'budget_target' | 'budget_cap' | 'price_coefficient') => async (e: React.FocusEvent<HTMLInputElement>) => {
    const v = Number(e.target.value.replace(',', '.'))
    if (!Number.isFinite(v) || v <= 0) return
    await saveSetting(k, v)
    setMsg('Enregistré.')
  }
  const hidden = recipes.filter((r) => r.hidden).length
  const disliked = recipes.filter((r) => r.disliked).length
  const liked = recipes.filter((r) => r.liked).length
  const pinned = recipes.filter((r) => r.pinned).length
  // Tant que rien n'est réglé, on considère qu'on a tout.
  const owned = settings.equipment ?? EQUIPMENT.map((e) => e.id)
  const toggleOwned = (id: string, on: boolean) => saveSetting('equipment', on ? [...owned, id] : owned.filter((x) => x !== id)).then(() => setMsg(null))
  const blocked = recipes.filter((r) => !r.hidden && !canMake(r, settings.equipment)).length

  return (
    <div className="page">
      <header className="page-head"><h1>Réglages</h1></header>

      <section className="form">
        <h2>Budget de la semaine</h2>
        <div className="grid2">
          <label>Objectif (€)<input inputMode="decimal" defaultValue={settings.budget_target} onBlur={num('budget_target')} /></label>
          <label>Plafond strict (€)<input inputMode="decimal" defaultValue={settings.budget_cap} onBlur={num('budget_cap')} /></label>
        </div>
        <p className="muted small">Le menu reste sous l’objectif dès qu’une semaine équilibrée y tient. Sinon, l’équilibre passe avant : l’objectif est dépassé le moins possible, et le plafond jamais.</p>
        <label>Coefficient de prix du magasin
          <input inputMode="decimal" defaultValue={settings.price_coefficient} onBlur={num('price_coefficient')} />
        </label>
        <p className="muted small">1 = prix moyens. Il s’ajuste tout seul quand vous saisissez le montant de vos tickets dans Courses. Exemple : 1,1 si votre magasin est 10 % plus cher.</p>
        {msg && <p className="muted small">{msg}</p>}
      </section>

      <NeedsSettings />
      <AvoidedFoodsSettings />
      <MenuBalanceSettings />

      <section>
        <h2>Notre équipement</h2>
        <p className="muted small">Décoche ce que vous n’avez pas : le menu ne proposera que les recettes faisables avec le reste. Plaques, casseroles et poêles sont toujours comptées.</p>
        <div className="checks equipment-checks">
          {EQUIPMENT.map((e) => (
            <label key={e.id}><input type="checkbox" checked={owned.includes(e.id)} onChange={(x) => toggleOwned(e.id, x.target.checked)} /> {e.emoji} {e.label}</label>
          ))}
        </div>
        {settings.equipment && <p className="small">{blocked > 1 ? `${blocked} fiches mises` : `${blocked} fiche mise`} de côté faute d’appareil.</p>}
      </section>

      <section>
        <h2>Ingrédients</h2>
        <ul className="settings-links">
          <li><Link to="/prix"><span>🏷️ Prix et formats d’achat</span><span>›</span></Link></li>
          <li><Link to="/favoris"><span>♥ Favoris (recettes et gâteaux)</span><span>›</span></Link></li>
        </ul>
      </section>

      <section>
        <h2>Fiches</h2>
        <p>{recipes.length} recettes · {liked} likée{liked > 1 ? 's' : ''} · {pinned} épinglée{pinned > 1 ? 's' : ''} pour le prochain menu · {disliked} « bof » · {hidden} masquée{hidden > 1 ? 's' : ''}</p>
      </section>

      <section>
        <h2>Compte</h2>
        {isDemo ? (
          <>
            <p className="warn">Mode démo : les données restent sur cet appareil et ne sont pas partagées. Ajoute les clés Supabase pour partager à deux.</p>
            <button className="btn ghost" onClick={() => { if (confirm('Remettre les recettes de départ et effacer vos modifications sur cet appareil ?')) { resetDemo(); location.reload() } }}>Réinitialiser la démo</button>
          </>
        ) : (
          <>
            <p>Connecté·e : {email}</p>
            <button className="btn ghost" onClick={() => signOut().then(() => location.reload())}>Se déconnecter</button>
          </>
        )}
      </section>

      <section>
        <h2>Installer sur iPhone</h2>
        <ol className="small">
          <li>Ouvrir <strong>cook4me-ten.vercel.app</strong> dans <strong>Safari</strong> (pas Chrome).</li>
          <li>Toucher <strong>Partager</strong> (le carré avec une flèche vers le haut), en bas de l’écran.</li>
          <li>Faire défiler et choisir <strong>Sur l’écran d’accueil</strong>, puis <strong>Ajouter</strong>.</li>
          <li>Ouvrir cook4me depuis sa nouvelle icône et se connecter.</li>
        </ol>
        <ul className="settings-links">
          <li><Link to="/widget"><span>📱 Ajouter le widget « menu du jour »</span><span>›</span></Link></li>
        </ul>
      </section>
      <p className="muted small center">cook4me · version du {new Date(__APP_BUILD__).toLocaleString('fr-FR', { dateStyle: 'short', timeStyle: 'short' })} {supabase ? '' : '(démo)'}</p>
    </div>
  )
}
