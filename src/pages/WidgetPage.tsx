import { useEffect, useRef, useState } from 'react'
import { Link } from 'react-router-dom'

const SCRIPT_URL = `${import.meta.env.BASE_URL}scriptable/cook4me-widget.js`
const SCRIPTABLE_STORE = 'https://apps.apple.com/app/scriptable/id1405459188'

export function WidgetPage() {
  const [script, setScript] = useState<string | null>(null)
  const [copied, setCopied] = useState<'ok' | 'manual' | null>(null)
  const area = useRef<HTMLTextAreaElement>(null)

  // On charge le script à l'avance : sur iPhone, la copie doit se faire tout de suite au toucher.
  useEffect(() => { fetch(SCRIPT_URL).then((r) => r.text()).then(setScript).catch(() => setScript(null)) }, [])

  const copy = async () => {
    if (!script) return
    try {
      await navigator.clipboard.writeText(script)
      setCopied('ok')
    } catch {
      setCopied('manual')
      area.current?.focus()
      area.current?.select()
    }
  }

  return (
    <div className="page widget-page">
      <header className="page-head"><h1>Widget iPhone</h1><Link to="/reglages" className="link">‹ Réglages</Link></header>
      <p className="muted">Sur l’écran d’accueil : <strong>Midi</strong> (les restes de la veille), <strong>Ce soir</strong> et le <strong>gâteau</strong> de la semaine. Un toucher ouvre la recette.</p>

      <ol className="steps">
        <li>
          <strong>Installe Scriptable</strong> (gratuit) depuis l’App Store.
          <br /><a className="btn small ghost" href={SCRIPTABLE_STORE} target="_blank" rel="noreferrer">Ouvrir l’App Store</a>
        </li>
        <li>
          <strong>Copie le script</strong> avec ce bouton.
          <br /><button className="btn small" disabled={!script} onClick={copy}>{script ? '📋 Copier le script' : 'Chargement…'}</button>
          {copied === 'ok' && <span className="ok small"> ✓ Copié</span>}
          {copied === 'manual' && <p className="warn small">La copie automatique n’a pas marché : le texte ci-dessous est sélectionné, touche « Copier ».</p>}
        </li>
        <li>
          Ouvre <strong>Scriptable</strong>, touche <strong>+</strong> en haut à droite, puis touche la page blanche et choisis <strong>Coller</strong>.
          Touche le titre en haut (« Untitled Script ») et renomme-le <strong>cook4me</strong>. Touche <strong>OK</strong> en haut à gauche.
        </li>
        <li>
          Dans la liste, touche le script <strong>cook4me</strong> une fois : il te demande ton e-mail et ton mot de passe (les mêmes que dans l’app).
          L’aperçu du widget s’affiche : c’est bon. Ton mot de passe n’est pas gardé.
        </li>
        <li>
          Sur l’écran d’accueil, <strong>appuie longtemps</strong> sur un espace vide jusqu’à ce que les icônes bougent, puis touche <strong>Modifier</strong> (ou <strong>+</strong>) en haut à gauche,
          puis <strong>Ajouter un widget</strong>. Cherche <strong>Scriptable</strong>, choisis la taille <strong>moyenne</strong> (celle du milieu) et touche <strong>Ajouter le widget</strong>.
        </li>
        <li>
          Le widget est vide : touche-le (les icônes bougent encore), à la ligne <strong>Script</strong> choisis <strong>cook4me</strong>, puis touche à côté pour fermer.
          Touche <strong>OK</strong> en haut à droite.
        </li>
        <li>Fais pareil sur l’autre iPhone, avec <strong>son propre e-mail</strong>.</li>
      </ol>

      <p className="muted small">Le widget se met à jour tout seul (au moins chaque heure et juste après minuit). Si un jour il affiche « Ouvre ce script pour te connecter », refais l’étape 4.</p>

      <details className="staples">
        <summary>Voir le script</summary>
        <textarea ref={area} readOnly rows={10} value={script ?? ''} className="script-box" />
      </details>
    </div>
  )
}
