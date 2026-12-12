import { useState } from 'react'
import { Link } from 'react-router-dom'
import { useData } from '../data/DataContext'
import { isDemo, resetDemo, signOut, supabase } from '../lib/store'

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

  return (
    <div className="page">
      <header className="page-head"><h1>Réglages</h1></header>

      <section className="form">
        <h2>Budget de la semaine</h2>
        <div className="grid2">
          <label>Objectif (€)<input inputMode="decimal" defaultValue={settings.budget_target} onBlur={num('budget_target')} /></label>
          <label>Plafond strict (€)<input inputMode="decimal" defaultValue={settings.budget_cap} onBlur={num('budget_cap')} /></label>
        </div>
        <label>Coefficient de prix du magasin
          <input inputMode="decimal" defaultValue={settings.price_coefficient} onBlur={num('price_coefficient')} />
        </label>
        <p className="muted small">1 = prix moyens. Il sera ajusté tout seul quand vous saisirez le montant réel de vos tickets (étape 5). Exemple : 1,1 si votre magasin est 10 % plus cher.</p>
        {msg && <p className="muted small">{msg}</p>}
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
          <li>Ouvrir l’app dans Safari.</li>
          <li>Toucher Partager (carré avec une flèche).</li>
          <li>Choisir « Sur l’écran d’accueil », puis Ajouter.</li>
        </ol>
      </section>
      <p className="muted small center">cook4me · étape 1 {supabase ? '' : '(démo)'}</p>
    </div>
  )
}
